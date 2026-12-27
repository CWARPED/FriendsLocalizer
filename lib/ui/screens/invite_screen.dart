import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/onboarding.dart';
import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/relay_status.dart';
import 'settings_screen.dart';

/// Invitation d'un groupe : QR à faire scanner, ou lien à partager.
class InviteScreen extends StatelessWidget {
  final String groupId;
  final String groupName;
  const InviteScreen(
      {super.key, required this.groupId, required this.groupName});

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final repo = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('Inviter dans $groupName')),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          // Recalculé si le relais change : l'invitation embarque son adresse.
          final payload = repo.inviteFor(groupId);
          final link = inviteLink(payload);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (repo.relayStatus == RelayStatus.notConfigured)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: RelayAlert(
                      status: RelayStatus.notConfigured,
                      onFix: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SettingsScreen())),
                    ),
                  ),
                Text('Fais scanner ce QR par ton ami',
                    style: TextStyle(color: p.textPrimary, fontSize: 16)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16)),
                  child: QrImageView(data: link, size: 240),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.ios_share),
                    label: const Text('Partager le lien'),
                    onPressed: () => Share.share(link),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: Tooltip(
                    message: 'Copier le lien',
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.copy),
                      label: const Text('Copier le lien'),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await Clipboard.setData(ClipboardData(text: link));
                        messenger.showSnackBar(
                            const SnackBar(content: Text('Lien copié')));
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                    'Ce lien ouvre le groupe à qui le possède : '
                    'ne le donne qu\'à tes amis.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.textMuted, fontSize: 13)),
              ],
            ),
          );
        },
      ),
    );
  }
}
