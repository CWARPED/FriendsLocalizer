import 'package:flutter/material.dart';
import '../../app/update.dart';
import '../l10n.dart';
import '../theme.dart';
import '../update_source.dart';

/// Bandeau « Version x disponible » en haut de l'accueil : « Installer », ou
/// la croix pour écarter cette version. Invisible quand il n'y a rien.
class UpdateBanner extends StatefulWidget {
  final UpdateSource source;
  const UpdateBanner({super.key, required this.source});

  @override
  State<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<UpdateBanner> {
  UpdateInfo? _update;

  @override
  void initState() {
    super.initState();
    widget.source.available().then((u) {
      if (mounted && u != null) setState(() => _update = u);
    });
  }

  @override
  Widget build(BuildContext context) {
    final u = _update;
    if (u == null) return const SizedBox.shrink();
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 4, 2, 4),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.accentSoft),
        ),
        child: Row(
          children: [
            Icon(Icons.system_update_alt, color: p.accentSoft, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(l.updateAvailable(u.name),
                  style: TextStyle(color: p.textPrimary, fontSize: 14)),
            ),
            TextButton(
                onPressed: () => widget.source.install(u),
                child: Text(l.install)),
            IconButton(
              tooltip: l.later,
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.close, size: 20, color: p.textMuted),
              onPressed: () async {
                await widget.source.dismiss(u);
                if (mounted) setState(() => _update = null);
              },
            ),
          ],
        ),
      ),
    );
  }
}
