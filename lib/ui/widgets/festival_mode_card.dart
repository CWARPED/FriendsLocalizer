import 'dart:io';
import 'package:flutter/material.dart';
import '../festival_controller.dart';
import '../theme.dart';
import 'app_card.dart';

/// Carte « mode festival » en haut de l'accueil : l'interrupteur, puis — quand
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
    if (mounted) setState(() => _status = s);
  }

  Future<void> _toggle(bool v) async {
    if (_busy) return;
    setState(() => _busy = true);
    if (v) {
      final ok = await _controller.start();
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Autorise la localisation et les notifications '
                'pour activer le mode festival.')));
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
                    Text('Mode festival',
                        style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w600)),
                    Text(
                      s.on
                          ? 'Tes amis te trouvent, écran éteint'
                          : 'Reste localisable écran éteint',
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
            if (s.ready)
              _line(p, ok: true, text: 'Prêt pour le festival')
            else ...[
              if (!s.gpsOn)
                _line(p,
                    text: 'GPS éteint',
                    action: 'Allumer',
                    onFix: () => _fix(_controller.fixGps)),
              if (!s.locationGranted)
                _line(p,
                    text: 'Localisation refusée',
                    action: 'Autoriser',
                    onFix: () => _fix(_controller.fixLocation))
              else if (!s.locationAlways)
                _line(p,
                    text: 'Localisation : choisis « Toujours »',
                    action: 'Régler',
                    onFix: () => _fix(_controller.fixLocation)),
              if (!s.notifications)
                _line(p,
                    text: 'Notifications bloquées',
                    action: 'Autoriser',
                    onFix: () => _fix(_controller.fixNotifications)),
              if (!s.batteryUnrestricted)
                _line(p,
                    text: 'Batterie : Android peut couper l\'app',
                    action: 'Corriger',
                    onFix: () => _fix(_controller.fixBattery)),
            ],
          ],
        ],
      ),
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
