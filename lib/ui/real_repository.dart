import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import '../crypto/directory_card.dart';
import '../crypto/identity.dart';
import '../crypto/group.dart';
import '../crypto/meeting_point.dart';
import '../crypto/member_removal.dart';
import '../app/fixed_location.dart';
import '../app/geolocator_location_provider.dart';
import '../app/location_service.dart';
import '../app/log.dart';
import '../app/member.dart';
import '../app/onboarding.dart';
import '../app/sensors.dart';
import '../mesh/config.dart';
import '../mesh/mesh_node.dart';
import '../mesh/real_scheduler.dart';
import '../mesh/transport.dart';
import '../net/server_gateway_transport.dart';
import '../net/directory_client.dart';
import '../net/url.dart';
import 'app_repository.dart';
import 'store.dart';

/// Dépôt réel : vraie crypto + persistance via [Store] + lien avec le relais.
/// Construire avec [RealRepository.load] (hydrate l'état depuis le store).
///
/// Deux exemplaires peuvent tourner en même temps : celui de l'écran, et celui
/// du service d'arrière-plan (mode festival), chargé avec `readOnly: true`.
/// Seul celui de l'écran écrit sur le disque ; il prévient l'autre de recharger
/// via [onConfigChanged].
class RealRepository extends AppRepository {
  final Store _store;

  /// Vrai dans le service d'arrière-plan : ne jamais écrire le stockage (sinon
  /// une copie ancienne écraserait les groupes modifiés à l'écran).
  final bool readOnly;

  /// Appelé quand les groupes, le prénom ou le relais changent.
  void Function()? onConfigChanged;

  /// Appelé quand un AUTRE membre sonne le ralliement (écran comme service
  /// d'arrière-plan) : c'est là qu'on affiche la notification.
  void Function(RallyEvent event)? onRally;

  /// Appelé quand un membre répond à un ralliement que J'AI sonné (ou change
  /// d'avis) : c'est là qu'on me prévient.
  void Function(RallyAnswerEvent event)? onRallyAnswer;

  /// Appelé quand un ralliement est annulé (rendez-vous supprimé) : la
  /// notification correspondante est à retirer.
  void Function(String groupId, int timestampMs)? onRallyCancelled;

  /// Dernier ralliement par groupe, avec les réponses. Gardé dans
  /// `rallies.json`, que l'écran ET le service écrivent (seule exception à la
  /// lecture seule du service) : un ralliement reçu écran éteint se retrouve
  /// ainsi en rouvrant l'app.
  final Map<String, _Rally> _rallies = {};
  static const _kRallies = 'rallies.json';

  /// Écart d'horloge toléré entre téléphones pour un ralliement reçu.
  static const int _rallySkewMs = 5 * 60 * 1000;

  /// Un ralliement s'affiche (et accepte des réponses) pendant ce délai.
  static const int kRallyActiveMs = 30 * 60 * 1000;

  /// Fabrique le transport Bluetooth (fourni par l'app sur Android ; absent en
  /// test et dans le service d'arrière-plan).
  final LinkTransport Function()? bleFactory;

  /// Relais utilisé quand aucun n'est enregistré ('' = aucun : les tests
  /// n'appellent ainsi jamais un vrai serveur).
  final String defaultRelayUrl;

  Identity? _identity;
  String _identityName = '';
  late AppSettings _settings = AppSettings(serverUrl: defaultRelayUrl);
  final List<_StoredGroup> _groups = [];

  static const _kGroups = 'groups.json';
  static const _kSettings = 'settings.json';
  static const _kIdentityBytes = 'identity.bytes';
  static const _kIdentityName = 'identity.name';

  /// Ne pas re-synchroniser l'annuaire plus souvent (sauf demande explicite).
  static const int _dirSyncIntervalMs = 5 * 60 * 1000;

  // --- Session (lien relais + moteur de localisation) ---
  ServerGatewayTransport? _transport;
  LinkTransport? _ble;
  MeshNode? _node; // gardé en vie jusqu'à la fin de la session
  LocationService? _location;
  DirectoryClient? _directory;
  FixedLocationProvider? _fixed;
  LocationProvider? _locationProvider; // GPS sur mobile, fixe sur desktop
  LinkState _link = LinkState.stopped;
  int _lastDirSyncMs = 0;
  Future<void>? _syncing;
  bool _disposed = false;

  /// Groupes crypto (clés dérivées mémorisées), par identifiant.
  final Map<String, Group> _crypto = {};

  /// Liste PARTAGÉE avec le LocationService : la modifier suffit pour qu'un
  /// groupe créé/rejoint/quitté soit pris en compte à chaud.
  final List<Group> _activeGroups = [];

  final Map<String, LocatedPosition> _located = {};
  final _random = Random.secure();

  /// Dernier rendez-vous connu par groupe, y compris « retiré » (pour ne pas
  /// ressusciter un ancien). Sa forme scellée est gardée dans `groups.json`.
  final Map<String, MeetingPoint> _meeting = {};

  RealRepository._(
      this._store, this.readOnly, this.bleFactory, this.defaultRelayUrl);

  static Future<RealRepository> load(
    Store store, {
    bool readOnly = false,
    LinkTransport Function()? bleFactory,
    String defaultRelayUrl = '',
  }) async {
    final repo =
        RealRepository._(store, readOnly, bleFactory, defaultRelayUrl);
    await repo._hydrate();
    return repo;
  }

  Future<void> _hydrate() async {
    // Identité
    try {
      final idB64 = _store.getString(_kIdentityBytes);
      if (idB64 != null) {
        _identity = await Identity.fromBytes(base64.decode(idB64));
        _identityName = _store.getString(_kIdentityName) ?? '';
      }
    } catch (e) {
      logWarn('identité illisible', e);
      _identity = null; // identité corrompue -> ré-onboarding
    }
    // Groupes
    try {
      final gJson = _store.getString(_kGroups);
      if (gJson != null) {
        final list = json.decode(gJson) as List;
        _groups
          ..clear()
          ..addAll(list.map((e) => _StoredGroup.fromJson(e as Map<String, dynamic>)));
      }
    } catch (e) {
      logWarn('groupes illisibles', e);
      _groups.clear(); // sauvegarde corrompue -> repli sur vide
    }
    // Réglages
    try {
      final sJson = _store.getString(_kSettings);
      if (sJson != null) {
        final m = json.decode(sJson) as Map<String, dynamic>;
        final savedUrl = (m['serverUrl'] as String? ?? '').trim();
        _settings = AppSettings(
          // Rien d'enregistré (ou champ vidé) : relais par défaut.
          serverUrl: savedUrl.isEmpty ? defaultRelayUrl : savedUrl,
          bluetoothEnabled: m['ble'] as bool? ?? false,
          myLat: (m['lat'] as num?)?.toDouble() ?? 0,
          myLon: (m['lon'] as num?)?.toDouble() ?? 0,
          themeMode: _parseThemeChoice(m['theme']),
          compassView: m['compass'] as bool? ?? true,
          tutorialSeen: (m['tuto'] as num?)?.toInt() ?? 0,
        );
      }
    } catch (e) {
      logWarn('réglages illisibles', e); // réglages par défaut conservés
    }
    _syncActiveGroups();
    // Rendez-vous gardés sur le téléphone (visibles même sans réseau).
    for (final g in _groups) {
      final b64 = g.rdvB64;
      if (b64 == null) continue;
      try {
        final mp = await MeetingPoint.open(base64.decode(b64), _cryptoGroup(g));
        if (mp != null) _meeting[g.id] = mp;
      } catch (e) {
        logWarn('rendez-vous du groupe ${g.id} illisible', e);
      }
    }
    _loadRallies();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // --- Identité ---

  @override
  AppIdentity? get identity => _identity == null
      ? null
      : AppIdentity(_identityName, memberId(_identity!.signPublicKey));

  @override
  Future<void> createIdentity(String name) async {
    final id = await Identity.generate();
    _identity = id;
    _identityName = name;
    await _store.setString(_kIdentityBytes, base64.encode(id.toBytes()));
    await _store.setString(_kIdentityName, name);
    _notify();
  }

  @override
  Future<void> renameIdentity(String name) async {
    final me = _identity;
    final n = name.trim();
    if (me == null || n.isEmpty || n == _identityName) return;
    _identityName = n;
    await _store.setString(_kIdentityName, n);
    final myPub = base64.encode(me.signPublicKey);
    for (final g in _groups) {
      final i = g.roster.indexWhere((m) => m.pubB64 == myPub);
      if (i >= 0) g.roster[i] = _StoredMember(n, myPub);
    }
    await _persistGroups();
    _notify();
    onConfigChanged?.call();
    unawaited(_announceRoster()); // republie ma fiche et prévient les groupes
  }

  // --- Groupes ---

  @override
  List<GroupSummary> get groups => _groups
      .map((g) => GroupSummary(g.id, g.name, g.roster.length))
      .toList(growable: false);

  @override
  List<GroupMember> members(String groupId) {
    final g = _groupById(groupId);
    if (g == null) return const [];
    return g.roster
        .map((m) => GroupMember(memberId(base64.decode(m.pubB64)), m.name))
        .toList(growable: false);
  }

  String _newGroupId() {
    final b = List<int>.generate(8, (_) => _random.nextInt(256));
    return 'g${b.map((x) => x.toRadixString(16).padLeft(2, '0')).join()}';
  }

  @override
  Future<GroupSummary> createGroup(String name) async {
    final me = _identity;
    final group = await Group.create(_newGroupId());
    final roster = <_StoredMember>[
      if (me != null)
        _StoredMember(_identityName, base64.encode(me.signPublicKey)),
    ];
    final stored = _StoredGroup(group.groupId, name,
        base64.encode(group.groupSecret), roster);
    _groups.add(stored);
    await _groupsChanged();
    return GroupSummary(stored.id, stored.name, stored.roster.length);
  }

  @override
  Future<void> leaveGroup(String groupId) async {
    final g = _groupById(groupId);
    if (g == null) return;
    final leaving = _announceLeave(_cryptoGroup(g), groupId);
    // En ligne : on attend (brièvement) que l'annonce soit partie avant de
    // se désabonner du canal, pour que les autres me voient partir aussitôt.
    if (relayStatus == RelayStatus.connected) {
      await leaving.timeout(const Duration(seconds: 3), onTimeout: () {});
    } else {
      unawaited(leaving); // au mieux, sans bloquer
    }
    _groups.remove(g);
    _crypto.remove(groupId);
    _meeting.remove(groupId);
    if (_rallies.remove(groupId) != null) await _saveRallies();
    await _groupsChanged(sync: false);
  }

  @override
  Future<bool> removeMember(String groupId, String targetId) async {
    final g = _groupById(groupId);
    final me = _identity;
    final dir = _directoryClient();
    if (g == null || me == null || dir == null) return false;
    final i = g.roster
        .indexWhere((m) => memberId(base64.decode(m.pubB64)) == targetId);
    if (i < 0) return false;
    final target = base64.decode(g.roster[i].pubB64);
    if (targetId == memberId(me.signPublicKey)) return false; // pas moi
    try {
      final group = _cryptoGroup(g);
      final keys = await group.keys();
      // L'avis prend la place de sa fiche sur le relais : les autres le
      // retirent en relisant l'annuaire. S'il rouvre l'app, sa fiche
      // reprend la place et il revient.
      final ok = await dir.publish(
          channel: keys.channelId,
          token: keys.relayToken,
          slot: targetId,
          card: await MemberRemoval.seal(me: me, group: group, target: target));
      if (!ok) return false;
      g.roster.removeWhere((m) => m.pubB64 == base64.encode(target));
      group.members
        ..clear()
        ..addAll(
            g.roster.map((m) => Member(m.name, base64.decode(m.pubB64))));
      await _groupsChanged(sync: false);
      await _location?.send(
          groupId: groupId, type: kTypeRosterChanged, payload: Uint8List(0));
      return true;
    } catch (e) {
      logWarn('retrait d\'un membre', e);
      return false;
    }
  }

  /// Remplace ma fiche par une fiche « parti » pour que les autres me retirent.
  Future<void> _announceLeave(Group group, String groupId) async {
    final me = _identity;
    final dir = _directoryClient();
    if (me == null || dir == null) return;
    try {
      final keys = await group.keys();
      await dir.publish(
        channel: keys.channelId,
        token: keys.relayToken,
        slot: memberId(me.signPublicKey),
        card: await DirectoryCard.seal(
            me: me, group: group, name: _identityName, left: true),
      );
      await _location?.send(
          groupId: groupId, type: kTypeRosterChanged, payload: Uint8List(0));
    } catch (e) {
      logWarn('annonce de départ', e);
    }
  }

  @override
  String inviteFor(String groupId) {
    final g = _groupById(groupId);
    final me = _identity;
    return GroupInvite(
      groupId: groupId,
      groupName: g?.name ?? '',
      groupSecret: g == null ? Uint8List(32) : base64.decode(g.secretB64),
      creatorName: _identityName,
      creatorSignPublicKey: me?.signPublicKey ?? Uint8List(32),
      relayUrl: _relayConfigured ? _settings.serverUrl : '',
    ).encode();
  }

  @override
  Future<void> joinFromInvite(String payload, {bool adoptRelay = false}) async {
    final invite = GroupInvite.decode(payload);
    final inviteRelay = normalizeRelayUrl(invite.relayUrl);
    if (isRelayConfigured(inviteRelay) &&
        inviteRelay != _settings.serverUrl &&
        (adoptRelay || !_relayConfigured)) {
      updateSettings(_settings.copyWith(serverUrl: inviteRelay));
    }
    if (_groupById(invite.groupId) != null) return; // idempotent
    final me = _identity;
    final roster = <_StoredMember>[
      _StoredMember(invite.creatorName,
          base64.encode(invite.creatorSignPublicKey)),
      if (me != null)
        _StoredMember(_identityName, base64.encode(me.signPublicKey)),
    ];
    final name = invite.groupName.isEmpty ? invite.groupId : invite.groupName;
    _groups.add(_StoredGroup(invite.groupId, name,
        base64.encode(invite.groupSecret), roster));
    await _groupsChanged();
  }

  /// À appeler après tout changement de la liste des groupes : enregistre,
  /// met le moteur et les abonnements à jour, prévient l'écran et le service.
  Future<void> _groupsChanged({bool sync = true}) async {
    await _persistGroups();
    _syncActiveGroups();
    await _pushSubscriptions();
    _notify();
    onConfigChanged?.call();
    if (sync) unawaited(_announceRoster());
  }

  /// Publie ma fiche, puis prévient les membres connectés de relire
  /// l'annuaire : un nouveau venu (ou un nouveau prénom) apparaît chez eux
  /// tout de suite, sans attendre leur prochaine synchronisation.
  Future<void> _announceRoster() async {
    await ensureConnected();
    await _syncDirectory(force: true);
    final location = _location;
    if (location == null || _disposed) return;
    for (final g in List.of(_groups)) {
      await location.send(
          groupId: g.id, type: kTypeRosterChanged, payload: Uint8List(0));
    }
  }

  Timer? _rosterTimer;
  int _lastRosterSyncMs = 0;

  /// Quelqu'un signale un changement de membres (ou un inconnu parle sur un de
  /// mes canaux) : relire l'annuaire, au plus une fois toutes les 2 s pour
  /// qu'un bavard ne me fasse pas interroger le relais en boucle.
  void _rosterHint() {
    if (_disposed || _rosterTimer != null) return;
    final wait =
        2000 - (DateTime.now().millisecondsSinceEpoch - _lastRosterSyncMs);
    _rosterTimer = Timer(Duration(milliseconds: wait.clamp(100, 2000)), () async {
      _rosterTimer = null;
      if (_disposed) return;
      _lastRosterSyncMs = DateTime.now().millisecondsSinceEpoch;
      await _syncDirectory(force: true);
    });
  }

  AppThemeChoice _parseThemeChoice(Object? v) {
    if (v is String) {
      for (final c in AppThemeChoice.values) {
        if (c.name == v) return c;
      }
    }
    return AppThemeChoice.auto;
  }

  _StoredGroup? _groupById(String id) {
    for (final g in _groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  Future<void> _persistGroups() async {
    if (readOnly) return;
    await _store.setString(
        _kGroups, json.encode(_groups.map((g) => g.toJson()).toList()));
  }

  /// Groupe crypto correspondant au groupe stocké (créé une fois, puis gardé :
  /// ses clés dérivées sont mémorisées).
  Group _cryptoGroup(_StoredGroup g) => _crypto[g.id] ??= Group(
        g.id,
        base64.decode(g.secretB64),
        g.roster
            .map((m) => Member(m.name, base64.decode(m.pubB64)))
            .toList(),
      );

  void _syncActiveGroups() {
    final wanted = <Group>[];
    for (final g in _groups) {
      try {
        wanted.add(_cryptoGroup(g));
      } catch (e) {
        logWarn('groupe ${g.id} illisible', e);
      }
    }
    _activeGroups
      ..clear()
      ..addAll(wanted);
  }

  int _subscriptionVersion = 0;

  Future<void> _pushSubscriptions() async {
    final t = _transport;
    if (t == null) return;
    final version = ++_subscriptionVersion;
    final subs = <(String, String)>[];
    for (final g in List.of(_activeGroups)) {
      final k = await g.keys();
      subs.add((k.channelId, k.relayToken));
    }
    // Un appel plus récent (liste de groupes plus à jour) a pris le relais.
    if (version != _subscriptionVersion || !identical(t, _transport)) return;
    t.setSubscriptions(subs);
  }

  // --- Réglages ---

  @override
  AppSettings get settings => _settings;

  bool get _relayConfigured => isRelayConfigured(_settings.serverUrl);

  @override
  void updateSettings(AppSettings settings) {
    if (settings.serverUrl.trim().isEmpty) {
      settings = settings.copyWith(serverUrl: defaultRelayUrl);
    }
    final sessionChanged = settings.serverUrl != _settings.serverUrl ||
        settings.bluetoothEnabled != _settings.bluetoothEnabled;
    _settings = settings;
    if (!readOnly) {
      _store.setString(
          _kSettings,
          json.encode({
            'serverUrl': settings.serverUrl,
            'ble': settings.bluetoothEnabled,
            'lat': settings.myLat,
            'lon': settings.myLon,
            'theme': settings.themeMode.name,
            'compass': settings.compassView,
            'tuto': settings.tutorialSeen,
          }));
    }
    _fixed?.point = myPosition;
    // Changer de relais (ou de transports) coupe la session en cours ; elle se
    // reconstruit aussitôt sur la nouvelle configuration, sans redémarrer l'app.
    if (sessionChanged) {
      _teardownSession();
      onConfigChanged?.call();
      unawaited(ensureConnected());
    }
    _notify();
  }

  void _teardownSession() {
    final t = _transport;
    t?.onState = null;
    unawaited(t?.stop());
    unawaited(_ble?.stop());
    _directory?.close();
    _transport = null;
    _ble = null;
    _node = null;
    _location = null;
    _directory = null;
    _fixed = null;
    _locationProvider = null;
    _link = LinkState.stopped;
    _lastDirSyncMs = 0;
    _located.clear();
  }

  @override
  RelayStatus get relayStatus {
    if (!_relayConfigured) return RelayStatus.notConfigured;
    if (_transport == null) return RelayStatus.connecting;
    return switch (_link) {
      LinkState.connected => RelayStatus.connected,
      LinkState.connecting => RelayStatus.connecting,
      LinkState.waiting || LinkState.stopped => RelayStatus.offline,
    };
  }

  // --- Localisation ---

  @override
  GeoPoint get myPosition => GeoPoint(_settings.myLat, _settings.myLon);

  @override
  Future<GeoPoint> currentPosition() async {
    try {
      final fix = await _provider().current();
      return fix?.point ?? myPosition;
    } catch (e) {
      logWarn('position courante', e);
      return myPosition;
    }
  }

  @override
  Stream<GeoPoint> positionUpdates() {
    final p = _provider();
    if (p is GeolocatorLocationProvider) {
      return p.stream().map((f) => f.point);
    }
    return const Stream.empty(); // desktop/test : pas de flux GPS
  }

  /// Mobile → vrai GPS ; desktop/test → position manuelle des réglages.
  LocationProvider _provider() {
    final existing = _locationProvider;
    if (existing != null) return existing;
    final p = defaultLocationProvider(manualFallback: myPosition);
    if (p is FixedLocationProvider) _fixed = p;
    return _locationProvider = p;
  }

  DirectoryClient? _directoryClient() {
    if (!_relayConfigured) return null;
    return _directory ??=
        DirectoryClient(directoryBaseFromWs(_settings.serverUrl));
  }

  @override
  Future<void> refreshGroups() => _syncDirectory(force: true);

  /// Publie ma fiche et fusionne celles des autres dans la liste des membres,
  /// pour chaque groupe. Un seul passage à la fois ; tolérant au hors-ligne.
  Future<void> _syncDirectory({bool force = false}) {
    if (_identity == null || _groups.isEmpty || _disposed) {
      return Future.value();
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force && now - _lastDirSyncMs < _dirSyncIntervalMs) {
      return Future.value();
    }
    final running = _syncing;
    // Demande explicite pendant un passage déjà parti : il a pu lire l'annuaire
    // trop tôt (ou échouer) ; on en refait un juste après.
    if (force && running != null) {
      return running.then((_) => _syncDirectory(force: true));
    }
    return _syncing ??= _doSyncDirectory().whenComplete(() => _syncing = null);
  }

  Future<void> _doSyncDirectory() async {
    final me = _identity;
    final dir = _directoryClient();
    if (me == null || dir == null) return;
    final myPubB64 = base64.encode(me.signPublicKey);
    final mySlot = memberId(me.signPublicKey);
    var changed = false;
    var allOk = true;
    for (final g in List.of(_groups)) {
      try {
        final group = _cryptoGroup(g);
        final keys = await group.keys();
        await dir.publish(
          channel: keys.channelId,
          token: keys.relayToken,
          slot: mySlot,
          card: await DirectoryCard.seal(
              me: me, group: group, name: _identityName),
        );
        final blobs =
            await dir.cards(channel: keys.channelId, token: keys.relayToken);
        var relayRdvTs = -1; // âge du rendez-vous connu du relais
        for (final blob in blobs) {
          final card = await DirectoryCard.open(blob, group);
          if (card == null) {
            // Pas une fiche de membre : peut-être le rendez-vous du groupe.
            final mp = await MeetingPoint.open(blob, group);
            if (mp != null) {
              if (mp.timestampMs > relayRdvTs) relayRdvTs = mp.timestampMs;
              await _cancelRallyIfCleared(g.id, mp);
              if (_adoptMeeting(g, mp, blob)) changed = true;
              continue;
            }
            // Ou un avis de retrait (membre fantôme effacé par un autre).
            final rm = await MemberRemoval.open(blob, group);
            if (rm != null) {
              final gone = base64.encode(rm.target);
              if (gone != myPubB64) {
                final before = g.roster.length;
                g.roster.removeWhere((m) => m.pubB64 == gone);
                if (g.roster.length != before) changed = true;
              }
            }
            continue; // sinon : illisible ou faux, ignoré
          }
          final pubB64 = base64.encode(card.signPublicKey);
          if (pubB64 == myPubB64) continue;
          final i = g.roster.indexWhere((m) => m.pubB64 == pubB64);
          if (card.left) {
            if (i >= 0) {
              g.roster.removeAt(i);
              changed = true;
            }
          } else if (i < 0) {
            g.roster.add(_StoredMember(card.name, pubB64));
            changed = true;
          } else if (g.roster[i].name != card.name) {
            g.roster[i] = _StoredMember(card.name, pubB64);
            changed = true;
          }
        }
        // Le groupe crypto suit la liste (sert à accepter les émetteurs).
        group.members
          ..clear()
          ..addAll(g.roster
              .map((m) => Member(m.name, base64.decode(m.pubB64))));
        // Le relais ne garde rien sur disque : s'il a perdu le rendez-vous
        // (redémarrage) ou n'a pas reçu le mien (posé hors ligne), je le
        // redépose. Tel quel : il reste signé par celui qui l'a posé.
        final mine = _meeting[g.id];
        final sealed = g.rdvB64;
        if (!readOnly &&
            mine != null &&
            sealed != null &&
            mine.timestampMs > relayRdvTs) {
          await dir.publish(
              channel: keys.channelId,
              token: keys.relayToken,
              slot: keys.meetingSlot,
              card: base64.decode(sealed));
        }
      } catch (e) {
        allOk = false; // relais indisponible : on réessaiera
        logWarn('annuaire du groupe ${g.id}', e);
      }
    }
    if (allOk) _lastDirSyncMs = DateTime.now().millisecondsSinceEpoch;
    if (changed && !_disposed) {
      await _persistGroups();
      _notify();
    }
  }

  /// Ouvre le lien avec le relais et synchronise l'annuaire (idempotent).
  /// Ne lève jamais : hors-ligne, le transport réessaie tout seul.
  @override
  Future<void> ensureConnected() async {
    final me = _identity;
    if (me == null || !_relayConfigured || _disposed) return;
    // Ralliement reçu ou réponse notée par l'autre isolate (écran / service).
    try {
      await _store.reload();
      if (_loadRallies()) _notify();
    } catch (e) {
      logWarn('relecture des ralliements', e);
    }
    if (_disposed) return;
    try {
      if (_transport == null) {
        await _buildSession(me);
      } else {
        _fixed?.point = myPosition;
        if (!_transport!.isConnected) await _transport!.start();
      }
    } catch (e) {
      logWarn('connexion au relais', e);
    }
    await _syncDirectory();
  }

  Future<void> _buildSession(Identity me) async {
    final transport = ServerGatewayTransport(relayWsUrl(_settings.serverUrl));
    final ble = _settings.bluetoothEnabled ? bleFactory?.call() : null;
    final location = LocationService(
      identity: me,
      myId: memberId(me.signPublicKey),
      groups: _activeGroups,
      location: _provider(),
      random: _random,
      nowMs: () => DateTime.now().millisecondsSinceEpoch,
      broadcast: (frame) => _node?.broadcastSealed(frame),
    );
    location.onLocated = (p) {
      _located[p.responderId] = p;
      _notify();
    };
    location.onMessage = (group, type, payload, senderPub, timestampMs) {
      if (type == kTypeMeetingPoint) {
        unawaited(_onMeetingMessage(group, payload));
      } else if (type == kTypeRally) {
        unawaited(_onRallyMessage(group, payload, senderPub, timestampMs));
      } else if (type == kTypeRallyReply) {
        unawaited(_onRallyReply(group, payload, senderPub, timestampMs));
      } else if (type == kTypeRosterChanged) {
        _rosterHint();
      }
    };
    location.onUnreadable = _rosterHint;
    _node = MeshNode(
      scheduler: RealScheduler(),
      transport: MultiTransport([transport, ?ble]),
      // Relais seul : re-diffuser ce qu'on reçoit ne ferait que le lui
      // renvoyer (radio allumée pour rien). Utile seulement avec le Bluetooth.
      config: MeshConfig(seenTtlMs: 60000, relayInbound: ble != null),
      random: _random,
      onDeliver: (frame) => location.handleIncoming(frame),
      bindInbound: (handleFrame, handleNeighbor) {
        transport.onFrame = handleFrame;
        transport.onNeighbor = handleNeighbor;
        ble?.onFrame = handleFrame;
        ble?.onNeighbor = handleNeighbor;
      },
    );
    transport.onState = (s) {
      _link = s;
      _notify();
    };
    _transport = transport;
    _ble = ble;
    _location = location;
    _syncActiveGroups();
    await _pushSubscriptions();
    if (ble != null) {
      unawaited(ble.start().catchError(
          (Object e) => logWarn('démarrage Bluetooth', e)));
    }
    await transport.start();
  }

  /// Coupe le lien avec le relais sans rien oublier (app en arrière-plan).
  /// [ensureConnected] le rétablit.
  @override
  Future<void> suspend() async {
    await _transport?.stop();
  }

  @override
  Future<void> requestLocation({
    required String groupId,
    required String targetId,
    bool live = false,
  }) async {
    await _location?.requestLocation(
        groupId: groupId, targetId: targetId, live: live);
  }

  @override
  LocatedPosition? located(String responderId) => _located[responderId];

  // --- Rendez-vous ---

  @override
  MeetingSpot? meetingPoint(String groupId) {
    final mp = _meeting[groupId];
    final g = _groupById(groupId);
    if (mp == null || mp.cleared || g == null) return null;
    final pubB64 = base64.encode(mp.signPublicKey);
    var by = '';
    for (final m in g.roster) {
      if (m.pubB64 == pubB64) by = m.name;
    }
    return MeetingSpot(
        GeoPoint(mp.latitude, mp.longitude), mp.label, by, mp.timestampMs);
  }

  /// Retient [mp] s'il est plus récent que celui qu'on connaît. Ne fait rien
  /// dans le service d'arrière-plan (il n'affiche rien et n'écrit jamais).
  bool _adoptMeeting(_StoredGroup g, MeetingPoint mp, Uint8List sealed) {
    if (readOnly) return false;
    final known = _meeting[g.id];
    if (known != null && known.timestampMs >= mp.timestampMs) return false;
    _meeting[g.id] = mp;
    g.rdvB64 = base64.encode(sealed);
    return true;
  }

  /// Rendez-vous reçu en direct d'un membre du groupe.
  Future<void> _onMeetingMessage(Group group, Uint8List sealed) async {
    final g = _groupById(group.groupId);
    if (g == null || _disposed) return;
    final mp = await MeetingPoint.open(sealed, group);
    if (mp == null) return;
    await _cancelRallyIfCleared(g.id, mp);
    if (!_adoptMeeting(g, mp, sealed)) return;
    await _persistGroups();
    _notify();
  }

  @override
  Future<bool> setMeetingPoint(String groupId, {String label = ''}) async {
    LocationFix? fix;
    try {
      fix = await _provider().current();
    } catch (e) {
      logWarn('position pour le rendez-vous', e);
    }
    if (fix == null) return false; // on ne pose pas un rendez-vous au hasard
    return _publishMeeting(groupId,
        latitude: fix.point.latitude,
        longitude: fix.point.longitude,
        label: label);
  }

  @override
  Future<void> clearMeetingPoint(String groupId) async {
    if (meetingPoint(groupId) == null) return;
    await _publishMeeting(groupId,
        latitude: 0, longitude: 0, label: '', cleared: true);
  }

  // --- Ralliement ---

  String get _myPubB64 => base64.encode(_identity?.signPublicKey ?? const []);

  String _nameOf(_StoredGroup g, String pubB64) {
    for (final m in g.roster) {
      if (m.pubB64 == pubB64) return m.name;
    }
    return '';
  }

  _Rally? _activeRally(String groupId) {
    final r = _rallies[groupId];
    if (r == null) return null;
    final age = DateTime.now().millisecondsSinceEpoch - r.ts;
    return !r.cancelled && age < kRallyActiveMs && age > -_rallySkewMs
        ? r
        : null;
  }

  /// Le rendez-vous [mp] vient d'être appris. S'il est « supprimé » et plus
  /// récent que le ralliement en cours, celui-ci est annulé : on n'appelle
  /// pas à un endroit qui n'existe plus. Vaut aussi pour le service.
  Future<void> _cancelRallyIfCleared(String groupId, MeetingPoint mp) async {
    final r = _rallies[groupId];
    if (!mp.cleared || r == null || r.cancelled || mp.timestampMs <= r.ts) {
      return;
    }
    r.cancelled = true;
    await _saveRallies();
    _notify();
    onRallyCancelled?.call(groupId, r.ts);
  }

  /// Fusionne [incoming] : un ralliement plus récent remplace l'ancien ; le
  /// même ralliement réunit les réponses (la plus récente de chacun gagne).
  bool _mergeRally(String groupId, _Rally incoming) {
    final known = _rallies[groupId];
    if (known == null || incoming.ts > known.ts) {
      _rallies[groupId] = incoming;
      return true;
    }
    if (incoming.ts != known.ts || incoming.callerPubB64 != known.callerPubB64) {
      return false;
    }
    var changed = false;
    if (incoming.cancelled && !known.cancelled) {
      known.cancelled = true; // annulé par l'autre isolate
      changed = true;
    }
    incoming.replies.forEach((pub, reply) {
      final old = known.replies[pub];
      if (old == null || reply.ts > old.ts) {
        known.replies[pub] = reply;
        changed = true;
      }
    });
    return changed;
  }

  /// Fusionne ce qui est enregistré (peut-être par l'autre isolate).
  bool _loadRallies() {
    var changed = false;
    try {
      final raw = _store.getString(_kRallies);
      if (raw == null) return false;
      (json.decode(raw) as Map<String, dynamic>).forEach((groupId, v) {
        if (_groupById(groupId) == null) return;
        if (_mergeRally(groupId, _Rally.fromJson(v as Map<String, dynamic>))) {
          changed = true;
        }
      });
    } catch (e) {
      logWarn('ralliements illisibles', e);
    }
    return changed;
  }

  Future<void> _saveRallies() async {
    try {
      await _store.reload();
      _loadRallies(); // ne pas écraser ce que l'autre isolate vient d'écrire
      final now = DateTime.now().millisecondsSinceEpoch;
      _rallies.removeWhere((_, r) => now - r.ts >= kRallyActiveMs);
      await _store.setString(_kRallies,
          json.encode(_rallies.map((k, r) => MapEntry(k, r.toJson()))));
    } catch (e) {
      logWarn('enregistrement des ralliements', e);
    }
  }

  @override
  RallyStatus? rally(String groupId) {
    final r = _activeRally(groupId);
    final g = _groupById(groupId);
    if (r == null || g == null) return null;
    final me = _myPubB64;
    final coming = <String>[];
    final notComing = <String>[];
    r.replies.forEach((pub, reply) {
      final name = _nameOf(g, pub);
      if (pub == me || name.isEmpty) return; // moi, ou parti du groupe
      (reply.coming ? coming : notComing).add(name);
    });
    return RallyStatus(
      callerName: _nameOf(g, r.callerPubB64),
      label: r.label,
      timestampMs: r.ts,
      mine: r.callerPubB64 == me,
      myAnswer: r.replies[me]?.coming,
      coming: coming..sort(),
      notComing: notComing..sort(),
    );
  }

  /// Vrai si un message peut partir maintenant (relais joint).
  Future<LocationService?> _readyToSend() async {
    await ensureConnected();
    return relayStatus == RelayStatus.connected ? _location : null;
  }

  @override
  Future<bool> ringRally(String groupId) async {
    final me = _identity;
    final spot = meetingPoint(groupId);
    if (me == null || spot == null) return false;
    // Rien n'est gardé pour plus tard : un ralliement qui arriverait dans une
    // heure n'aurait plus de sens. Hors ligne, on le dit.
    final location = await _readyToSend();
    if (location == null) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    final known = _rallies[groupId]?.ts ?? 0;
    final ts = now > known ? now : known + 1; // toujours plus récent
    await location.send(
        groupId: groupId,
        type: kTypeRally,
        timestampMs: ts,
        payload: Uint8List.fromList(utf8.encode(spot.label)));
    _mergeRally(groupId, _Rally(_myPubB64, ts, spot.label, {}));
    await _saveRallies();
    _notify();
    return true;
  }

  @override
  Future<bool> answerRally(String groupId, bool coming) async {
    final me = _identity;
    var r = _activeRally(groupId);
    if (me == null || r == null || r.callerPubB64 == _myPubB64) return false;
    final location = await _readyToSend();
    r = _activeRally(groupId); // a pu changer pendant la connexion
    if (location == null || r == null) return false;
    final ts = DateTime.now().millisecondsSinceEpoch;
    // La réponse rappelle le ralliement (qui, quand, où) : un membre qui l'a
    // manqué l'apprend ainsi, avec les réponses.
    await location.send(
        groupId: groupId,
        type: kTypeRallyReply,
        timestampMs: ts,
        payload: Uint8List.fromList(utf8.encode(json.encode({
          'c': r.callerPubB64,
          'ts': r.ts,
          'l': r.label,
          'a': coming,
        }))));
    r.replies[_myPubB64] = _RallyReply(coming, ts);
    await _saveRallies();
    _notify();
    return true;
  }

  /// Ralliement reçu d'un membre du groupe (déjà authentifié par l'enveloppe).
  Future<void> _onRallyMessage(Group group, Uint8List payload,
      List<int> senderPub, int timestampMs) async {
    final g = _groupById(group.groupId);
    if (g == null || _disposed) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if ((now - timestampMs).abs() > _rallySkewMs) return; // rejeu, retard
    final String label;
    try {
      label = utf8.decode(payload);
    } catch (_) {
      return;
    }
    if (label.runes.length > kMeetingLabelMax) return;
    final pubB64 = base64.encode(senderPub);
    // Déjà connu (le même message rejoué, ou déjà vu par l'autre isolate) :
    // pas de deuxième notification.
    if (!_mergeRally(g.id, _Rally(pubB64, timestampMs, label, {}))) return;
    await _saveRallies();
    _notify();
    onRally?.call(RallyEvent(
        groupId: g.id,
        groupName: g.name,
        fromName: _nameOf(g, pubB64),
        label: label,
        timestampMs: timestampMs));
  }

  /// Réponse d'un membre au ralliement en cours.
  Future<void> _onRallyReply(Group group, Uint8List payload,
      List<int> senderPub, int timestampMs) async {
    final g = _groupById(group.groupId);
    if (g == null || _disposed) return;
    try {
      final m = json.decode(utf8.decode(payload)) as Map<String, dynamic>;
      final caller = m['c'] as String;
      final ts = (m['ts'] as num).toInt();
      final label = m['l'] as String;
      final coming = m['a'] as bool;
      final sender = base64.encode(senderPub);
      final age = DateTime.now().millisecondsSinceEpoch - ts;
      if (age >= kRallyActiveMs || age < -_rallySkewMs) return;
      if (sender == caller || label.runes.length > kMeetingLabelMax) return;
      if (base64.decode(caller).length != 32) return;
      final known = _rallies[g.id];
      final before = known != null && known.ts == ts
          ? known.replies[sender]?.coming
          : null;
      if (!_mergeRally(
          g.id,
          _Rally(caller, ts, label,
              {sender: _RallyReply(coming, timestampMs)}))) {
        return;
      }
      await _saveRallies();
      _notify();
      // C'est mon ralliement et la réponse est nouvelle : on me prévient.
      if (caller == _myPubB64 && before != coming) {
        onRallyAnswer?.call(RallyAnswerEvent(
            groupId: g.id,
            groupName: g.name,
            fromName: _nameOf(g, sender),
            coming: coming,
            label: label,
            rallyTimestampMs: ts,
            fromKey: sender));
      }
    } catch (e) {
      logWarn('réponse au ralliement illisible', e);
    }
  }

  Future<bool> _publishMeeting(
    String groupId, {
    required double latitude,
    required double longitude,
    required String label,
    bool cleared = false,
  }) async {
    final me = _identity;
    final g = _groupById(groupId);
    if (me == null || g == null || readOnly) return false;
    final group = _cryptoGroup(g);
    // Toujours plus récent que celui qu'on remplace, même si l'horloge d'un
    // autre téléphone avance.
    final now = DateTime.now().millisecondsSinceEpoch;
    var known = _meeting[groupId]?.timestampMs ?? 0;
    // Une suppression doit aussi être plus récente que le ralliement en
    // cours, pour l'annuler chez tout le monde.
    final rallyTs = _rallies[groupId]?.ts ?? 0;
    if (cleared && rallyTs > known) known = rallyTs;
    final sealed = await MeetingPoint.seal(
      me: me,
      group: group,
      latitude: latitude,
      longitude: longitude,
      label: label,
      timestampMs: now > known ? now : known + 1,
      cleared: cleared,
    );
    final mp = await MeetingPoint.open(sealed, group);
    if (mp == null || !_adoptMeeting(g, mp, sealed)) return false;
    await _cancelRallyIfCleared(groupId, mp);
    await _persistGroups(); // d'abord chez moi : marche aussi hors ligne
    _notify();
    // Puis au groupe : en direct pour ceux qui sont connectés, et sur le
    // relais pour ceux qui ouvriront l'app plus tard. Sans bloquer l'écran ;
    // en cas d'échec, la prochaine synchronisation le redépose.
    unawaited(_location?.send(
        groupId: groupId, type: kTypeMeetingPoint, payload: sealed));
    unawaited(() async {
      try {
        final keys = await group.keys();
        await _directoryClient()?.publish(
            channel: keys.channelId,
            token: keys.relayToken,
            slot: keys.meetingSlot,
            card: sealed);
      } catch (e) {
        logWarn('dépôt du rendez-vous', e);
      }
    }());
    return true;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _rosterTimer?.cancel();
    final t = _transport;
    final b = _ble;
    _teardownSession();
    await t?.stop();
    await b?.stop();
    super.dispose();
  }
}

class _StoredMember {
  final String name;
  final String pubB64;
  const _StoredMember(this.name, this.pubB64);
  Map<String, dynamic> toJson() => {'name': name, 'pub': pubB64};
  factory _StoredMember.fromJson(Map<String, dynamic> j) =>
      _StoredMember(j['name'] as String, j['pub'] as String);
}

class _StoredGroup {
  final String id;
  final String name;
  final String secretB64;
  final List<_StoredMember> roster;

  /// Rendez-vous du groupe sous sa forme scellée (signée + chiffrée), ou null.
  String? rdvB64;
  _StoredGroup(this.id, this.name, this.secretB64, this.roster, {this.rdvB64});
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'secret': secretB64,
        'roster': roster.map((m) => m.toJson()).toList(),
        'rdv': ?rdvB64,
      };
  factory _StoredGroup.fromJson(Map<String, dynamic> j) => _StoredGroup(
        j['id'] as String,
        j['name'] as String,
        j['secret'] as String,
        (j['roster'] as List)
            .map((e) => _StoredMember.fromJson(e as Map<String, dynamic>))
            .toList(),
        rdvB64: j['rdv'] as String?,
      );
}

class _RallyReply {
  final bool coming;
  final int ts;
  const _RallyReply(this.coming, this.ts);
}

/// Un ralliement et les réponses reçues (clés = clés publiques en base64).
class _Rally {
  final String callerPubB64;
  final int ts;
  final String label;
  final Map<String, _RallyReply> replies;

  /// Annulé : le rendez-vous a été supprimé depuis.
  bool cancelled;
  _Rally(this.callerPubB64, this.ts, this.label, this.replies,
      {this.cancelled = false});

  Map<String, dynamic> toJson() => {
        'c': callerPubB64,
        'ts': ts,
        'l': label,
        'r': replies.map((k, v) => MapEntry(k, [v.coming, v.ts])),
        if (cancelled) 'x': true,
      };

  factory _Rally.fromJson(Map<String, dynamic> j) => _Rally(
        j['c'] as String,
        (j['ts'] as num).toInt(),
        j['l'] as String,
        (j['r'] as Map<String, dynamic>).map((k, v) => MapEntry(
            k, _RallyReply((v as List)[0] as bool, (v[1] as num).toInt()))),
        cancelled: j['x'] == true,
      );
}
