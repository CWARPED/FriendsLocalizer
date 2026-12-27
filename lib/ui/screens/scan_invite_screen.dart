import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../app/onboarding.dart';
import '../app_scope.dart';
import '../join_flow.dart';
import '../l10n.dart';

/// Scanne un QR d'invitation, confirme le nom du groupe, puis rejoint.
/// ADAPTATEUR DEVICE : n'est ouvert que sur mobile (cf. JoinGroupScreen).
class ScanInviteScreen extends StatefulWidget {
  const ScanInviteScreen({super.key});

  @override
  State<ScanInviteScreen> createState() => _ScanInviteScreenState();
}

class _ScanInviteScreenState extends State<ScanInviteScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handling = false; // évite les dialogues multiples

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
      body: MobileScanner(controller: _controller, onDetect: _onDetect),
    );
  }
}
