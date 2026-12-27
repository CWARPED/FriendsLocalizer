import 'package:flutter/material.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';

/// Libellé court de l'état du relais.
String relayStatusLabel(AppLocalizations l, RelayStatus s) => switch (s) {
      RelayStatus.connected => l.relayConnected,
      RelayStatus.connecting => l.relayConnecting,
      RelayStatus.offline => l.relayOffline,
      RelayStatus.notConfigured => l.relayNotConfigured,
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
        Text(relayStatusLabel(context.l10n, status),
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
                  ? context.l10n.relayAlertNone
                  : context.l10n.relayAlertOffline,
              style: TextStyle(color: p.textPrimary, fontSize: 13),
            ),
          ),
          if (onFix != null)
            TextButton(onPressed: onFix, child: Text(context.l10n.settings)),
        ],
      ),
    );
  }
}
