import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../festival_controller.dart';
import '../festival_deadline.dart';
import '../l10n.dart';
import '../theme.dart';
import 'app_card.dart';

/// Carte « Rester trouvable » (ex-« mode festival ») en haut de l'accueil : l'interrupteur, puis — quand
/// le mode est actif — le bilan « prêt pour le festival » : soit tout va bien,
/// soit la liste de ce qui peut te rendre introuvable, avec un bouton par ligne.
class FestivalModeCard extends StatefulWidget {
  /// Injectable pour les tests / captures ; sinon le vrai téléphone.
  final FestivalController? controller;
  const FestivalModeCard({super.key, this.controller});

  @override
  State<FestivalModeCard> createState() => _FestivalModeCardState();
}

class _FestivalModeCardState extends State<FestivalModeCard>
    with WidgetsBindingObserver {
  FestivalStatus _status = const FestivalStatus(on: false);
  bool _busy = false;

  /// Réveil unique à l'heure d'arrêt, pour que la carte repasse à « éteint »
  /// si elle est restée à l'écran.
  Timer? _expiry;

  late final FestivalController _controller =
      widget.controller ?? const DeviceFestivalController();

  /// Hors téléphone (desktop) et sans contrôleur injecté : rien à interroger.
  bool get _active =>
      widget.controller != null || Platform.isAndroid || Platform.isIOS;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_active) _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _expiry?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Au retour des réglages système (où l'utilisateur a pu changer une
    // permission ou rallumer le GPS), on resynchronise l'état affiché.
    if (state == AppLifecycleState.resumed && _active) _refresh();
  }

  Future<void> _refresh() async {
    final s = await _controller.status();
    if (!mounted) return;
    setState(() => _status = s);
    _expiry?.cancel();
    _expiry = null;
    final until = s.untilMs;
    if (s.on && until != null) {
      final left = until - DateTime.now().millisecondsSinceEpoch;
      // Le service vérifie toutes les 30 s : on relit un peu après.
      if (left > 0) {
        _expiry = Timer(Duration(milliseconds: left + 40000), _refresh);
      }
    }
  }

  /// Feuille de choix de la durée ; l'heure d'arrêt repart de maintenant.
  Future<void> _pickDuration() async {
    final l = context.l10n;
    final current = _status.untilMs == null ? 0 : _status.durationMinutes;
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l.stayFindableFor,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
            ),
            for (final m in [...kFestivalDurationsMin, 0])
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(m == 0 ? l.noTimeLimit : l.hoursShort(m ~/ 60)),
                trailing: m == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, m),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _fix(() => _controller.setDuration(picked));
  }

  Future<void> _toggle(bool v) async {
    if (_busy) return;
    setState(() => _busy = true);
    if (v) {
      final ok = await _controller.start();
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.stayFindableNeedPerms)));
      }
    } else {
      await _controller.stop();
    }
    if (!mounted) return;
    await _refresh();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _fix(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    await action();
    if (!mounted) return;
    await _refresh();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    final s = _status;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: s.on ? p.accentSoft : p.raised,
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(s.on ? Icons.podcasts : Icons.podcasts_outlined,
                    size: 22, color: s.on ? p.screen : p.textMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.stayFindable,
                        style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w600)),
                    Text(
                      s.on ? l.stayFindableOn : l.stayFindableOff,
                      style: TextStyle(color: p.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Switch(value: s.on, onChanged: _busy ? null : _toggle),
            ],
          ),
          if (s.on) ...[
            const SizedBox(height: 10),
            _durationLine(p, s),
            if (s.ready)
              _line(p, ok: true, text: l.allReady)
            else ...[
              if (!s.gpsOn)
                _line(p,
                    text: l.gpsOff,
                    action: l.turnOn,
                    onFix: () => _fix(_controller.fixGps)),
              if (!s.locationGranted)
                _line(p,
                    text: l.locationDenied,
                    action: l.allow,
                    onFix: () => _fix(_controller.fixLocation))
              else if (!s.locationAlways)
                _line(p,
                    text: l.locationAlways,
                    action: l.adjust,
                    onFix: () => _fix(_controller.fixLocation)),
              if (!s.notifications)
                _line(p,
                    text: l.notificationsBlocked,
                    action: l.allow,
                    onFix: () => _fix(_controller.fixNotifications)),
              if (!s.batteryUnrestricted)
                _line(p,
                    text: l.batteryRestricted,
                    action: l.fix,
                    onFix: () => _fix(_controller.fixBattery)),
            ],
          ],
        ],
      ),
    );
  }

  /// Durée : « Arrêt à 03:15 » ou « Sans limite », avec le bouton Changer.
  Widget _durationLine(AppPalette p, FestivalStatus s) {
    final l = context.l10n;
    final until = s.untilMs;
    final text = until == null
        ? l.noTimeLimit
        : l.autoStopAt(TimeOfDay.fromDateTime(
                DateTime.fromMillisecondsSinceEpoch(until))
            .format(context));
    return Row(
      children: [
        Icon(Icons.timer_outlined, size: 20, color: p.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child:
              Text(text, style: TextStyle(color: p.textPrimary, fontSize: 14)),
        ),
        TextButton(
          onPressed: _busy ? null : _pickDuration,
          child: Text(l.change),
        ),
      ],
    );
  }

  Widget _line(AppPalette p,
      {required String text,
      bool ok = false,
      String? action,
      VoidCallback? onFix}) {
    final color = ok ? p.ok : p.warn;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle : Icons.error_outline,
              size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: TextStyle(color: p.textPrimary, fontSize: 14)),
          ),
          if (action != null)
            TextButton(
              onPressed: _busy ? null : onFix,
              child: Text(action),
            )
          else
            const SizedBox(height: 40),
        ],
      ),
    );
  }
}
