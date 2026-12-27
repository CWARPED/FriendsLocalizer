import 'dart:io';
import 'package:flutter/material.dart';
import '../../app/onboarding.dart';
import '../app_scope.dart';
import '../join_flow.dart';
import '../theme.dart';
import '../widgets/app_card.dart';
import 'scan_invite_screen.dart';

class JoinGroupScreen extends StatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    setState(() => _error = null);
    if (tryDecodeInvite(_controller.text) == null) {
      setState(() => _error = 'Invitation invalide');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final joined =
        await confirmAndJoin(context, AppScope.of(context), _controller.text);
    if (joined == null) return; // annulé
    navigator.popUntil((r) => r.isFirst);
    messenger.showSnackBar(const SnackBar(content: Text('Groupe rejoint')));
  }

  @override
  Widget build(BuildContext context) {
    final canScan = Platform.isAndroid || Platform.isIOS;
    final p = Theme.of(context).extension<AppPalette>()!;
    return Scaffold(
      appBar: AppBar(title: const Text('Rejoindre un groupe')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              onTap: canScan
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ScanInviteScreen()))
                  : null,
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(Icons.qr_code_scanner,
                      size: 36, color: canScan ? p.accentSoft : p.textMuted),
                  const SizedBox(height: 8),
                  Text(
                      canScan
                          ? 'Scanner un QR code'
                          : 'Scanner un QR (caméra indisponible ici)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: canScan ? p.textPrimary : p.textMuted,
                          fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('ou colle le lien reçu',
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'fl://join#…',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _join, child: const Text('Rejoindre')),
          ],
        ),
      ),
    );
  }
}
