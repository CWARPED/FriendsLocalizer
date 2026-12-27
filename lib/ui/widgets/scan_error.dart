import 'package:flutter/material.dart';
import '../l10n.dart';
import '../theme.dart';

/// Affiché à la place de la caméra quand le scan du QR ne peut pas démarrer :
/// dit pourquoi et propose le geste qui débloque (autoriser, ou réessayer).
class ScanError extends StatelessWidget {
  /// Vrai : la permission caméra est refusée. Faux : autre panne.
  final bool denied;

  /// Détail technique (code d'erreur), montré en petit pour le diagnostic.
  final String detail;
  final VoidCallback onFix;
  const ScanError(
      {super.key,
      required this.denied,
      required this.detail,
      required this.onFix});

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.no_photography_outlined, size: 48, color: p.warn),
            const SizedBox(height: 14),
            Text(denied ? l.cameraDenied : l.cameraUnavailable,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textPrimary, fontSize: 18)),
            if (detail.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(detail,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 12)),
            ],
            const SizedBox(height: 18),
            FilledButton(
                onPressed: onFix, child: Text(denied ? l.allow : l.retry)),
          ],
        ),
      ),
    );
  }
}
