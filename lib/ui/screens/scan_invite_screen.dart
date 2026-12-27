import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../app/log.dart';
import '../../app/onboarding.dart';
import '../app_scope.dart';
import '../join_flow.dart';
import '../l10n.dart';
import '../widgets/scan_error.dart';

/// Scanne un QR d'invitation, confirme le nom du groupe, puis rejoint.
/// ADAPTATEUR DEVICE : n'est ouvert que sur mobile (cf. JoinGroupScreen).
///
/// Si la caméra ne démarre pas (permission refusée, panne), l'écran le dit et
/// propose de corriger, au lieu de rester noir.
class ScanInviteScreen extends StatefulWidget {
  const ScanInviteScreen({super.key});

  @override
  State<ScanInviteScreen> createState() => _ScanInviteScreenState();
}

class _ScanInviteScreenState extends State<ScanInviteScreen>
    with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController();
  bool _handling = false; // évite les dialogues multiples

  /// Vrai quand on a envoyé l'utilisateur dans les réglages du téléphone pour
  /// autoriser la caméra : à son retour, on relance.
  bool _awaitingSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  /// Retour des réglages du téléphone : on relance la caméra. Seulement dans
  /// ce cas : relancer à chaque retour redemanderait la permission en boucle
  /// à quelqu'un qui vient de la refuser.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _awaitingSettings) {
      _awaitingSettings = false;
      unawaited(_restart());
    }
  }

  Future<void> _openSettings() async {
    _awaitingSettings = true;
    await Geolocator.openAppSettings();
  }

  /// Arrêt puis redémarrage : l'arrêt efface l'erreur mémorisée (dont
  /// « permission refusée »), sans quoi le démarrage ne ferait rien.
  Future<void> _restart() async {
    try {
      await _controller.stop();
      await _controller.start();
    } catch (e) {
      logWarn('redémarrage de la caméra', e);
    }
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handling) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || tryDecodeInvite(raw) == null) {
        continue; // QR non-invitation : ignorer
      }
      _handling = true;
      await _controller.stop();
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final joinedText = context.l10n.groupJoined;
      final joined = await confirmAndJoin(context, AppScope.of(context), raw);
      if (joined != null) {
        navigator.popUntil((r) => r.isFirst); // retour accueil
        messenger.showSnackBar(SnackBar(content: Text(joinedText)));
      } else if (mounted) {
        await _controller.start(); // reprend le scan
        _handling = false;
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.scanTitle)),
      body: MobileScanner(
        controller: _controller,
        onDetect: _onDetect,
        placeholderBuilder: (context) =>
            const Center(child: CircularProgressIndicator()),
        errorBuilder: (context, error) {
          final denied =
              error.errorCode == MobileScannerErrorCode.permissionDenied;
          final message = error.errorDetails?.message;
          return ScanError(
            denied: denied,
            detail: denied
                ? ''
                : [error.errorCode.name, ?message]
                    .join(' · '),
            // Refusée : Android ne redemande pas toujours ; on ouvre les
            // réglages de l'app (le retour relance la caméra).
            onFix: denied ? _openSettings : _restart,
          );
        },
      ),
    );
  }
}
