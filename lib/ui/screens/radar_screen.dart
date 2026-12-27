import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/geo.dart';
import '../../app/heading.dart';
import '../../app/member.dart';
import '../../app/radar.dart';
import '../../app/sensors.dart';
import '../../crypto/meeting_point.dart' show kMeetingLabelMax;
import '../../app/compass_heading_provider.dart';
import '../app_repository.dart';
import '../app_scope.dart';
import '../../app/proximity.dart';
import '../friend_colors.dart';
import '../haptics.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/compass_view.dart';
import '../widgets/friend_dot.dart';
import '../widgets/location_alert.dart';
import '../widgets/radar_view.dart';
import '../widgets/rally_banner.dart';
import '../widgets/relay_status.dart';
import 'group_detail_screen.dart';
import 'invite_screen.dart';

/// Écran de localisation d'un groupe. Dès l'ouverture il demande la position
/// des amis ; « Suivre 5 min » la redemande toutes les 10 s.
///
/// Deux vues, au choix (mémorisé) :
///  - boussole (défaut) : une flèche vers UN ami (le plus proche, ou celui
///    qu'on touche), distance au centre ;
///  - radar : tous les amis placés autour de soi.
/// [headingProvider] et [locationAccess] sont injectables pour les tests.
class RadarScreen extends StatefulWidget {
  final String groupId;
  final String groupName;
  final HeadingProvider? headingProvider;
  final LocationAccess locationAccess;

  /// Cible visée dès l'ouverture (ex. `kPlaceTargetId` quand on arrive d'une
  /// notification de ralliement). `null` = l'ami le plus proche.
  final String? initialTargetId;

  /// Appelé quand on arrive tout près de la cible visée (défaut : vibration).
  final VoidCallback? onNear;
  const RadarScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    this.headingProvider,
    this.locationAccess = const DeviceLocationAccess(),
    this.initialTargetId,
    this.onNear,
  });

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> {
  late final HeadingProvider _heading;
  late final Stream<HeadingReading> _headingStream;
  final Set<String> _hidden = {};
  late String? _selected = widget.initialTargetId; // cible guidée (flèche)
  int _lastRallyMs = 0; // anti double appui sur la cloche
  final ProximityTrigger _proximity = ProximityTrigger();
  bool _listExpanded = true;
  int? _sessionEndMs;
  Timer? _ticker;
  int _lastLiveRequestMs = 0; // dernière re-demande pendant la session
  int _pingTick = 0; // +1 à chaque demande envoyée (onde sur le radar)
  GeoPoint? _me; // ma position courante (GPS sur mobile) ; null tant qu'inconnue
  bool _started = false;
  StreamSubscription<GeoPoint>? _posSub; // suit ma position tant que l'écran vit

  /// Pendant une session, on redemande la position des amis à cet intervalle
  /// (sinon le « il y a … » ne ferait que grandir).
  static const int _liveRequestIntervalMs = 10000;

  @override
  void initState() {
    super.initState();
    _heading = widget.headingProvider ?? defaultHeadingProvider();
    // Une seule souscription pour toute la vie de l'écran : `readings()` n'est
    // appelé qu'ici (le lisseur du provider est à état — cf. Plan B).
    _headingStream = _heading.readings();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start(AppScope.of(context));
  }

  /// À l'ouverture : demande tout de suite la position des amis, puis suit la
  /// mienne tant que l'écran est ouvert (centre du radar toujours à jour).
  Future<void> _start(AppRepository repo) async {
    await _request(live: false);
    if (!mounted) return;
    _posSub = repo.positionUpdates().listen((g) {
      if (mounted) setState(() => _me = g);
    });
  }

  /// Met à jour [_me] avec ma position courante (vrai GPS sur mobile).
  Future<void> _refreshMe(AppRepository repo) async {
    final pos = await repo.currentPosition();
    if (!mounted) return;
    setState(() => _me = pos);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _posSub?.cancel();
    super.dispose();
  }

  void _send(AppRepository repo, {required bool live}) {
    repo.requestLocation(
        groupId: widget.groupId, targetId: kAllMembers, live: live);
    if (mounted) setState(() => _pingTick++);
  }

  Future<void> _request({required bool live}) async {
    final repo = AppScope.of(context);
    // Ma position d'abord, sans attendre le réseau (utile hors ligne).
    final me = _refreshMe(repo);
    await repo.ensureConnected();
    if (!mounted) return;
    _send(repo, live: live);
    await me;
    if (!mounted || !live) return;
    final startMs = DateTime.now().millisecondsSinceEpoch;
    _lastLiveRequestMs = startMs;
    setState(() => _sessionEndMs = startMs + kSessionDurationMs);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final end = _sessionEndMs;
      if (!mounted || end == null || nowMs >= end) {
        t.cancel();
        if (mounted) setState(() => _sessionEndMs = null);
        return;
      }
      // Redemande régulièrement pour rafraîchir la position des amis.
      if (nowMs - _lastLiveRequestMs >= _liveRequestIntervalMs) {
        _lastLiveRequestMs = nowMs;
        _send(repo, live: true);
      }
      setState(() {}); // décompte + fraîcheur ; ma position via _posSub
    });
  }

  /// Arrête la session en cours.
  void _stopSession() {
    _ticker?.cancel();
    setState(() => _sessionEndMs = null);
  }

  void _toggleSelect(String memberId) => setState(() {
        _selected = _selected == memberId ? null : memberId;
        _hidden.remove(memberId);
      });

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            // On ne se localise pas soi-même : exclure son propre identifiant.
            final myId = repo.identity?.memberId;
            final members = repo
                .members(widget.groupId)
                .where((m) => m.memberId != myId)
                .toList();
            return StreamBuilder<HeadingReading>(
              stream: _headingStream,
              builder: (context, snap) {
                final reading = snap.data;
                final headingDeg = reading?.degrees ?? 0;
                final me = _me ?? repo.myPosition;
                final now = DateTime.now().millisecondsSinceEpoch;
                final inputs = [
                  for (final m in members)
                    if (!_hidden.contains(m.memberId))
                      RadarInput(m.memberId, m.name, repo.located(m.memberId)),
                ];
                final targets = buildRadarTargets(
                    me: me,
                    headingDegrees: headingDeg,
                    inputs: inputs,
                    nowMs: now);
                // Boussole : sans choix explicite, on vise l'ami le plus proche
                // (jamais le rendez-vous : lui, on le choisit).
                RadarTarget? nearest;
                for (final t in targets) {
                  if (nearest == null ||
                      t.distanceMeters < nearest.distanceMeters) {
                    nearest = t;
                  }
                }
                // Rendez-vous du groupe : un endroit, dessiné avec les amis.
                final spot = repo.meetingPoint(widget.groupId);
                if (spot != null) {
                  targets.add(placeTarget(
                      me: me,
                      headingDegrees: headingDeg,
                      place: spot.point,
                      name: spot.label.isEmpty ? l.meetingPoint : spot.label));
                }
                final compass = repo.settings.compassView;
                RadarTarget? guided;
                for (final t in targets) {
                  if (t.memberId == _selected) guided = t;
                }
                // Alerte de proximité sur la cible de la flèche. Une position
                // ancienne ne compte pas : l'ami a pu bouger.
                final aimed = compass ? (guided ?? nearest) : guided;
                final reliable = aimed != null &&
                    (aimed.isPlace ||
                        aimed.freshnessSeconds <= kStaleAfterSeconds);
                if (_proximity.update(aimed?.memberId,
                    reliable ? aimed.distanceMeters : null)) {
                  (widget.onNear ?? vibrateArrived)();
                }
                final status = repo.relayStatus;
                return Column(
                  children: [
                    _topBar(context, p, status, repo),
                    if (status == RelayStatus.notConfigured ||
                        status == RelayStatus.offline)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                        child: RelayAlert(status: status),
                      ),
                    // Ralliement en cours : y répondre, voir qui vient.
                    if (repo.rally(widget.groupId) case final rally?)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                        child: RallyBanner(
                            rally: rally,
                            onAnswer: (coming) => _answer(repo, coming)),
                      ),
                    // Localisation coupée : sans elle, ni moi ni mes amis ne
                    // nous trouvons. Une fois rétablie, on relance.
                    LocationAlert(
                        access: widget.locationAccess,
                        onResolved: () => _request(live: false)),
                    if (reading == null)
                      _note(p, l.compassUnavailable),
                    if (reading != null &&
                        reading.reliability != HeadingReliability.good)
                      _note(p, l.compassUnreliable),
                    if (!compass && guided != null)
                      _guidance(context, p, guided),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Center(
                          child: compass
                              ? CompassView(
                                  targets: targets,
                                  headingDegrees: headingDeg,
                                  guidedId: (guided ?? nearest)?.memberId,
                                  onSelect: (id) =>
                                      setState(() => _selected = id),
                                  pingTick: _pingTick,
                                  emptyLabel: members.isEmpty
                                      ? l.nobodyToFind
                                      : l.searching,
                                )
                              : RadarView(
                                  targets: targets,
                                  headingDegrees: headingDeg,
                                  selectedId: _selected,
                                  onSelect: _toggleSelect,
                                  pingTick: _pingTick),
                        ),
                      ),
                    ),
                    _actions(p),
                    members.isEmpty
                        ? _alone(context, p)
                        : _list(context, repo, members, me, now, p,
                            compass ? (guided ?? nearest)?.memberId : _selected,
                            spot),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context, AppPalette p, RelayStatus status,
      AppRepository repo) {
    final compass = repo.settings.compassView;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: l.back,
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.groupName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700)),
                RelayStatusLabel(status),
              ],
            ),
          ),
          IconButton(
            tooltip: compass ? l.viewRadar : l.viewCompass,
            icon: Icon(compass ? Icons.radar : Icons.explore_outlined),
            onPressed: () => repo.updateSettings(
                repo.settings.copyWith(compassView: !compass)),
          ),
          IconButton(
            tooltip: l.meetingPoint,
            icon: Icon(repo.meetingPoint(widget.groupId) == null
                ? Icons.flag_outlined
                : Icons.flag),
            onPressed: () => _openMeetingSheet(repo),
          ),
          IconButton(
            tooltip: l.members,
            icon: const Icon(Icons.group_outlined),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        GroupDetailScreen(groupId: widget.groupId))),
          ),
        ],
      ),
    );
  }

  /// Feuille du rendez-vous : le poser LÀ OÙ JE SUIS (nom facultatif), ou le
  /// retirer. Deux gestes : drapeau, puis « Poser ici ».
  Future<void> _openMeetingSheet(AppRepository repo) async {
    final existing = repo.meetingPoint(widget.groupId);
    final result = await showModalBottomSheet<(_SheetAction, String)>(
      context: context,
      isScrollControlled: true, // suit le clavier
      showDragHandle: true,
      builder: (_) => _MeetingSheet(existing: existing),
    );
    if (!mounted || result == null) return;
    final (action, label) = result;
    if (action == _SheetAction.rally) return _ring(repo);
    if (action == _SheetAction.remove) {
      await repo.clearMeetingPoint(widget.groupId);
      if (mounted && _selected == kPlaceTargetId) {
        setState(() => _selected = null);
      }
      return;
    }
    final ok = await repo.setMeetingPoint(widget.groupId, label: label);
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.positionUnavailable)));
  }

  /// Sonne le ralliement : les autres membres reçoivent une notification.
  Future<void> _ring(AppRepository repo) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastRallyMs < 5000) return; // double appui
    _lastRallyMs = now;
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final ok = await repo.ringRally(widget.groupId);
    if (!ok) _lastRallyMs = 0; // rien n'est parti : on peut réessayer
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
          SnackBar(content: Text(ok ? l.rallySent : l.rallyNotSent)));
  }

  /// Répond au ralliement ; « j'arrive » pointe aussi la flèche dessus.
  Future<void> _answer(AppRepository repo, bool coming) async {
    final messenger = ScaffoldMessenger.of(context);
    final notSent = context.l10n.rallyNotSent;
    final ok = await repo.answerRally(widget.groupId, coming);
    if (!ok) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(notSent)));
      return;
    }
    if (mounted && coming && repo.meetingPoint(widget.groupId) != null) {
      setState(() => _selected = kPlaceTargetId);
    }
  }

  /// Guidage vers l'ami choisi : grosse flèche dans sa direction + distance.
  Widget _guidance(BuildContext context, AppPalette p, RadarTarget t) {
    final color = t.isPlace ? p.textPrimary : friendColor(context, t.memberId);
    final l = context.l10n;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
      decoration: BoxDecoration(
          color: p.card, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Transform.rotate(
            angle: t.angleDegrees * math.pi / 180,
            child: Icon(Icons.navigation, size: 46, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(distanceLabel(l, t.distanceMeters),
                    style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 30,
                        height: 1.1,
                        fontWeight: FontWeight.w700)),
                Text(targetCaption(l, t),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textMuted, fontSize: 14)),
              ],
            ),
          ),
          IconButton(
            tooltip: l.stopGuidance,
            icon: const Icon(Icons.close),
            onPressed: () => setState(() => _selected = null),
          ),
        ],
      ),
    );
  }

  Widget _actions(AppPalette p) {
    final l = context.l10n;
    final end = _sessionEndMs;
    final remaining = end == null
        ? null
        : sessionRemainingSeconds(end, DateTime.now().millisecondsSinceEpoch);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(l.refresh),
              onPressed: () => _request(live: false),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: remaining == null
                ? FilledButton.icon(
                    icon: const Icon(Icons.timer_outlined),
                    label: Text(l.follow5min),
                    onPressed: () => _request(live: true),
                  )
                : FilledButton.tonalIcon(
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: Text(l.stopWithTime(_mmss(remaining))),
                    onPressed: _stopSession,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _note(AppPalette p, String text) => Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration:
            BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(10)),
        child: Text(text, style: TextStyle(color: p.textMuted, fontSize: 13)),
      );

  Widget _alone(BuildContext context, AppPalette p) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            Text(context.l10n.aloneInGroup,
                style: TextStyle(color: p.textPrimary, fontSize: 15)),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.person_add_alt),
                label: Text(context.l10n.inviteFriends),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => InviteScreen(
                            groupId: widget.groupId,
                            groupName: widget.groupName))),
              ),
            ),
          ],
        ),
      );

  Widget _list(BuildContext context, AppRepository repo,
      List<GroupMember> members, GeoPoint me, int now, AppPalette p,
      String? highlighted, MeetingSpot? spot) {
    final shownCount =
        members.where((m) => !_hidden.contains(m.memberId)).length;
    return Material(
      color: p.card,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => setState(() => _listExpanded = !_listExpanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(context.l10n.friendsShown(shownCount),
                        style: TextStyle(color: p.textMuted, fontSize: 13)),
                  ),
                  Icon(_listExpanded ? Icons.expand_less : Icons.expand_more,
                      color: p.textMuted),
                ],
              ),
            ),
          ),
          if (_listExpanded)
            ConstrainedBox(
              // Bandeau de ralliement affiché : sur petit écran la liste se
              // tasse (elle défile) pour laisser sa place à la boussole.
              constraints: BoxConstraints(
                  maxHeight: repo.rally(widget.groupId) == null
                      ? 200
                      : (MediaQuery.sizeOf(context).height - 640)
                          .clamp(64.0, 200.0)),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  if (spot != null)
                    _placeRow(spot, me, p, highlighted == kPlaceTargetId),
                  for (final m in members)
                    _row(repo, m, repo.located(m.memberId), me, now, p,
                        m.memberId == highlighted),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Ligne du rendez-vous, en tête de liste : la toucher y pointe la flèche.
  Widget _placeRow(MeetingSpot spot, GeoPoint me, AppPalette p, bool selected) {
    final l = context.l10n;
    final distance = distanceLabel(l, distanceMeters(me, spot.point));
    return ListTile(
      dense: true,
      selected: selected,
      selectedTileColor: p.raised,
      leading: Icon(Icons.flag, size: 22, color: p.textPrimary),
      onTap: () => setState(() => _selected =
          _selected == kPlaceTargetId ? null : kPlaceTargetId),
      title: Text(spot.label.isEmpty ? l.meetingPoint : spot.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: p.textPrimary, fontSize: 15)),
      subtitle: Text(
          spot.byName.isEmpty
              ? distance
              : '$distance · ${l.meetingPointBy(spot.byName)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: p.textMuted, fontSize: 13)),
      trailing: IconButton(
        tooltip: l.rally,
        icon: const Icon(Icons.notifications_active_outlined),
        onPressed: () => _ring(AppScope.of(context)),
      ),
    );
  }

  Widget _row(AppRepository repo, GroupMember m, LocatedPosition? fix,
      GeoPoint me, int now, AppPalette p, bool selected) {
    final shown = !_hidden.contains(m.memberId);
    final l = context.l10n;
    final String subtitle;
    var stale = false;
    if (fix == null) {
      subtitle = l.waiting;
    } else {
      final age = ((now - fix.timestampMs) / 1000).floor();
      stale = age > kStaleAfterSeconds;
      subtitle =
          '${distanceLabel(l, distanceMeters(me, fix.point))} · ${ageLabel(l, age < 0 ? 0 : age)}';
    }
    return Opacity(
      opacity: shown ? 1 : 0.45,
      child: ListTile(
        dense: true,
        selected: selected,
        selectedTileColor: p.raised,
        leading: FriendDot(m.memberId, size: 20),
        // Toucher la ligne : guidage (flèche) vers cet ami.
        onTap: fix == null
            ? null
            : () => repo.settings.compassView
                ? setState(() {
                    _selected = m.memberId;
                    _hidden.remove(m.memberId);
                  })
                : _toggleSelect(m.memberId),
        title:
            Text(m.name, style: TextStyle(color: p.textPrimary, fontSize: 15)),
        subtitle: Text(subtitle,
            style: TextStyle(
                color: stale ? p.warn : p.textMuted, fontSize: 13)),
        trailing: Checkbox(
          value: shown,
          onChanged: (v) => setState(() {
            if (v == true) {
              _hidden.remove(m.memberId);
            } else {
              _hidden.add(m.memberId);
              if (_selected == m.memberId) _selected = null;
            }
          }),
        ),
      ),
    );
  }

  static String _mmss(int s) =>
      '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

enum _SheetAction { set, rally, remove }

/// Contenu de la feuille du rendez-vous. Se ferme en renvoyant
/// `(action, nom)`.
class _MeetingSheet extends StatefulWidget {
  final MeetingSpot? existing;
  const _MeetingSheet({required this.existing});

  @override
  State<_MeetingSheet> createState() => _MeetingSheetState();
}

class _MeetingSheetState extends State<_MeetingSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.label ?? '');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _set() => Navigator.pop(context, (_SheetAction.set, _name.text));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = Theme.of(context).extension<AppPalette>()!;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            24, 0, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.meetingPoint, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(l.meetingPointExplain,
                style: TextStyle(color: p.textMuted, fontSize: 14)),
            const SizedBox(height: 14),
            TextField(
              controller: _name,
              maxLength: kMeetingLabelMax,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _set(),
              decoration: InputDecoration(
                labelText: l.meetingPointName,
                hintText: l.meetingPointHint,
                counterText: '',
              ),
            ),
            const SizedBox(height: 14),
            if (widget.existing == null)
              FilledButton.icon(
                icon: const Icon(Icons.flag),
                label: Text(l.meetingPointSetHere),
                onPressed: _set,
              )
            else ...[
              FilledButton.icon(
                icon: const Icon(Icons.notifications_active_outlined),
                label: Text(l.rally),
                onPressed: () =>
                    Navigator.pop(context, (_SheetAction.rally, '')),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.flag_outlined),
                      label: Text(l.meetingPointSetHere),
                      onPressed: _set,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l.meetingPointRemove),
                      onPressed: () =>
                          Navigator.pop(context, (_SheetAction.remove, '')),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
