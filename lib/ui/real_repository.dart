import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import '../crypto/directory_card.dart';
import '../crypto/identity.dart';
import '../crypto/group.dart';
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
    unawaited(_syncDirectory(force: true)); // republie ma fiche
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
    unawaited(_announceLeave(_cryptoGroup(g))); // au mieux, sans bloquer
    _groups.remove(g);
    _crypto.remove(groupId);
    await _groupsChanged(sync: false);
  }

  /// Remplace ma fiche par une fiche « parti » pour que les autres me retirent.
  Future<void> _announceLeave(Group group) async {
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
    if (sync) unawaited(_syncDirectory(force: true));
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
        for (final blob in blobs) {
          final card = await DirectoryCard.open(blob, group);
          if (card == null) continue; // fiche illisible ou fausse : ignorée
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

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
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
  const _StoredGroup(this.id, this.name, this.secretB64, this.roster);
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'secret': secretB64,
        'roster': roster.map((m) => m.toJson()).toList(),
      };
  factory _StoredGroup.fromJson(Map<String, dynamic> j) => _StoredGroup(
        j['id'] as String,
        j['name'] as String,
        j['secret'] as String,
        (j['roster'] as List)
            .map((e) => _StoredMember.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
