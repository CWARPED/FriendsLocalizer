import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/radar.dart';
import '../friend_colors.dart';
import '../l10n.dart';
import '../theme.dart';

/// Au-delà de cet âge (secondes), une position est dessinée « ancienne »
/// (point creux) : l'ami a pu bouger depuis.
const int kStaleAfterSeconds = 120;

/// Cadran radar : toi au centre, anneaux légendés 50 m / 500 m, un point coloré
/// par ami (angle = direction, rayon = distance).
class RadarView extends StatefulWidget {
  final List<RadarTarget> targets;

  /// Cap de l'appareil (degrés). Sert à placer le repère « N » : en cap-en-haut,
  /// le nord se trouve à l'angle `-cap` et tourne quand on pivote le téléphone.
  /// 0 en repli nord-en-haut (le « N » reste alors en haut).
  final double headingDegrees;

  /// Ami mis en avant (les autres sont atténués). `null` = aucun.
  final String? selectedId;
  final void Function(String memberId)? onSelect;

  /// Incrémenté à chaque demande envoyée : déclenche une onde qui part du
  /// centre (« ma demande est partie »).
  final int pingTick;

  const RadarView({
    super.key,
    required this.targets,
    this.headingDegrees = 0,
    this.selectedId,
    this.onSelect,
    this.pingTick = 0,
  });


  @override
  State<RadarView> createState() => _RadarViewState();
}

class _RadarViewState extends State<RadarView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ping = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400), value: 1);

  @override
  void didUpdateWidget(RadarView old) {
    super.didUpdateWidget(old);
    if (old.pingTick != widget.pingTick) _ping.forward(from: 0);
  }

  @override
  void dispose() {
    _ping.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final brightness = Theme.of(context).brightness;
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = math.min(constraints.maxWidth, constraints.maxHeight);
          return SizedBox(
            width: size,
            height: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                    child: CustomPaint(
                        painter: _RadarBackdrop(
                            p,
                            widget.headingDegrees,
                            DefaultTextStyle.of(context).style.fontFamily,
                            context.l10n))),
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _ping,
                    builder: (context, _) => CustomPaint(
                        painter: _PingPainter(_ping.value, p.accentSoft)),
                  ),
                ),
                Positioned.fill(
                    child: CustomPaint(
                        painter: _RadarLines(widget.targets, brightness,
                            widget.selectedId, p.textPrimary))),
                for (final t in widget.targets)
                  ..._dotWidgets(t, size, brightness, p),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _dotWidgets(
      RadarTarget t, double size, Brightness brightness, AppPalette p) {
    final o = radarOffset(t.angleDegrees, t.radiusFraction, size);
    // Le rendez-vous (un endroit) : drapeau en couleur neutre.
    final color = t.isPlace
        ? p.textPrimary
        : colorForMember(t.memberId, brightness: brightness);
    final selected = widget.selectedId == t.memberId;
    final dimmed = widget.selectedId != null && !selected;
    final stale = t.freshnessSeconds > kStaleAfterSeconds;
    final d = selected ? 22.0 : 18.0;
    return [
      Positioned(
        left: o.dx - 56,
        top: o.dy - d / 2 - 6,
        width: 112,
        child: Opacity(
          opacity: dimmed ? 0.35 : 1,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onSelect == null
                ? null
                : () => widget.onSelect!(t.memberId),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 6),
                if (t.isPlace)
                  SizedBox(
                      height: d, child: Icon(Icons.flag, size: d + 4, color: color))
                else
                  Container(
                    width: d,
                    height: d,
                    decoration: BoxDecoration(
                      // Position ancienne : point creux.
                      color: stale ? Colors.transparent : color,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 3),
                    ),
                  ),
                const SizedBox(height: 2),
                // Nom et distance sur deux lignes distinctes : la distance
                // s'affiche toujours ; seul un nom très long est abrégé.
                Text(
                  t.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: color, fontSize: 13, fontWeight: FontWeight.w700),
                ),
                Text(
                  distanceLabel(context.l10n, t.distanceMeters),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(color: color, fontSize: 13, height: 1.1),
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }
}

class _RadarBackdrop extends CustomPainter {
  final AppPalette p;
  final double headingDegrees;
  final String? fontFamily;
  final AppLocalizations l;
  _RadarBackdrop(this.p, this.headingDegrees, this.fontFamily, this.l);

  void _label(Canvas canvas, String text, Offset center,
      {double size = 12, FontWeight weight = FontWeight.w400, Color? color}) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(
              fontFamily: fontFamily,
              color: color ?? p.textMuted,
              fontSize: size,
              fontWeight: weight)),
      textDirection: TextDirection.ltr,
    )..layout();
    // Petit fond pour rester lisible par-dessus les anneaux.
    final rect = Rect.fromCenter(
        center: center, width: tp.width + 8, height: tp.height + 2);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()..color = p.radarFace);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final rMax = size.width / 2 - 2;
    // Rayon utile des points (cf. radarOffset) : les anneaux s'y alignent.
    final rUse = size.width / 2 - kRadarEdgeMargin;
    canvas.drawCircle(c, rMax, Paint()..color = p.radarFace);
    final ring = Paint()
      ..color = p.radarRing
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, rUse, ring); // 500 m
    canvas.drawCircle(c, rUse * 0.5, ring); // 50 m
    // Légendes des anneaux (en bas, là où elles gênent le moins).
    _label(canvas, l.distanceMeters('50'), c + Offset(0, rUse * 0.5));
    _label(canvas, l.distanceMeters('500'), c + Offset(0, rUse));
    // Repère « N » : placé au cap géographique du nord en cap-en-haut, donc à
    // l'angle -cap. Il tourne autour du cadran quand on pivote le téléphone.
    final n = radarOffset(-headingDegrees, 1.0, size.width);
    _label(canvas, l.compassN, Offset(n.dx, n.dy),
        size: 14, weight: FontWeight.w700, color: p.textPrimary);
    // Toi, au centre.
    canvas.drawCircle(c, 7, Paint()..color = p.radarFace);
    canvas.drawCircle(c, 5, Paint()..color = p.radarMark);
  }

  @override
  bool shouldRepaint(covariant _RadarBackdrop old) =>
      !identical(old.p, p) ||
      old.headingDegrees != headingDegrees ||
      old.l.localeName != l.localeName;
}

/// Onde qui part du centre à chaque demande envoyée.
class _PingPainter extends CustomPainter {
  final double t; // 0 -> 1
  final Color color;
  _PingPainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final c = Offset(size.width / 2, size.height / 2);
    final r = (size.width / 2 - kRadarEdgeMargin) * Curves.easeOut.transform(t);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = color.withValues(alpha: 0.5 * (1 - t))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(covariant _PingPainter old) => old.t != t;
}

/// Fins traits de rappel du centre vers chaque ami (couleur de l'ami, atténuée).
class _RadarLines extends CustomPainter {
  final List<RadarTarget> targets;
  final Brightness brightness;
  final String? selectedId;
  final Color placeColor;
  _RadarLines(this.targets, this.brightness, this.selectedId, this.placeColor);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    for (final t in targets) {
      final o = radarOffset(t.angleDegrees, t.radiusFraction, size.width);
      final selected = selectedId == t.memberId;
      final paint = Paint()
        ..color = (t.isPlace
                ? placeColor
                : colorForMember(t.memberId, brightness: brightness))
            .withValues(alpha: selected ? 0.8 : 0.3)
        ..strokeWidth = selected ? 3 : 1.5;
      canvas.drawLine(c, Offset(o.dx, o.dy), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarLines old) => true;
}
