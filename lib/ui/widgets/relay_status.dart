import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';

/// Libellé court de l'état du relais.
String relayStatusLabel(RelayStatus s) => switch (s) {
      RelayStatus.connected => 'Connecté',
      RelayStatus.connecting => 'Connexion…',
      RelayStatus.offline => 'Hors ligne',
      RelayStatus.notConfigured => 'Relais non configuré',
    };

/// Pastille + libellé de l'état du relais.
class RelayStatusLabel extends StatelessWidget {
  final RelayStatus status;
  const RelayStatusLabel(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final color = status == RelayStatus.connected
        ? p.ok
        : status == RelayStatus.connecting
            ? p.textMuted
            : p.warn;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(relayStatusLabel(status),
            style: TextStyle(color: color, fontSize: 13)),
      ],
    );
  }
}

/// Bandeau d'alerte affiché seulement quand le relais pose problème.
/// [onFix] : action proposée (ouvrir les réglages).
class RelayAlert extends StatelessWidget {
  final RelayStatus status;
  final VoidCallback? onFix;
  const RelayAlert({super.key, required this.status, this.onFix});

  @override
  Widget build(BuildContext context) {
    if (status == RelayStatus.connected || status == RelayStatus.connecting) {
      return const SizedBox.shrink();
    }
    final p = Theme.of(context).extension<AppPalette>()!;
    final notConfigured = status == RelayStatus.notConfigured;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.warn),
      ),
      child: Row(
        children: [
          Icon(notConfigured ? Icons.link_off : Icons.cloud_off,
              color: p.warn, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              notConfigured
                  ? 'Aucun relais. Scanne une invitation ou saisis son adresse.'
                  : 'Relais injoignable. Nouvel essai automatique.',
              style: TextStyle(color: p.textPrimary, fontSize: 13),
            ),
          ),
          if (onFix != null)
            TextButton(onPressed: onFix, child: const Text('Réglages')),
        ],
      ),
    );
  }
}
