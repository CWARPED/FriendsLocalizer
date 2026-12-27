import 'package:flutter/material.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';

/// Bandeau du ralliement en cours : qui appelle, mes deux réponses possibles
/// (« J'arrive » / « Je ne viens pas », modifiables), et les réponses des
/// autres. Celui qui a sonné ne voit que les réponses.
class RallyBanner extends StatelessWidget {
  final RallyStatus rally;

  /// Appelé avec vrai (« j'arrive ») ou faux.
  final void Function(bool coming) onAnswer;
  const RallyBanner({super.key, required this.rally, required this.onAnswer});

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    final place = rally.label.isEmpty ? l.meetingPoint : rally.label;
    final who = rally.mine
        ? l.rallyMine
        : l.rallyNotifTitle(
            rally.callerName.isEmpty ? place : rally.callerName);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.accentSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_active, color: p.accentSoft, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(who,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Text(ageLabel(l, _age()),
                  style: TextStyle(color: p.textMuted, fontSize: 13)),
            ],
          ),
          if (!rally.mine) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _answer(true, Icons.check, l.rallyYes)),
                const SizedBox(width: 10),
                Expanded(child: _answer(false, Icons.close, l.rallyNo)),
              ],
            ),
          ],
          if (rally.coming.isNotEmpty || rally.notComing.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (final n in rally.coming) _reply(p, n, true),
                for (final n in rally.notComing) _reply(p, n, false),
              ],
            ),
          ],
        ],
      ),
    );
  }

  int _age() {
    final s =
        (DateTime.now().millisecondsSinceEpoch - rally.timestampMs) ~/ 1000;
    return s < 0 ? 0 : s;
  }

  /// Ma réponse choisie est pleine, l'autre en contour.
  Widget _answer(bool coming, IconData icon, String label) {
    final child = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
      ),
    );
    const style = ButtonStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)));
    return rally.myAnswer == coming
        ? FilledButton(
            style: style, onPressed: () => onAnswer(coming), child: child)
        : OutlinedButton(
            style: style, onPressed: () => onAnswer(coming), child: child);
  }

  Widget _reply(AppPalette p, String name, bool coming) => Row(
        key: ValueKey('rally-${coming ? 'yes' : 'no'}-$name'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(coming ? Icons.check_circle : Icons.cancel,
              size: 16, color: coming ? p.ok : p.textMuted),
          const SizedBox(width: 4),
          Text(name,
              style: TextStyle(
                  color: coming ? p.textPrimary : p.textMuted, fontSize: 13)),
        ],
      );
}
