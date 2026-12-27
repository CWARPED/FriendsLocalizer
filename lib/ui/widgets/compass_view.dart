import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/proximity.dart';
import '../../app/radar.dart';
import '../friend_colors.dart';
import '../l10n.dart';
import '../theme.dart';

/// Boussole vers un ami : une grosse flèche indique où marcher, la distance
/// est écrite au centre. Les autres amis sont des pastilles sur le pourtour
/// (toucher une pastille change d'ami). Le cadran (N/E/S/O) tourne avec le
/// téléphone.
class CompassView extends StatefulWidget {
  /// Tous les amis localisés (angle déjà relatif au cap de l'appareil).
  final List<RadarTarget> targets;

  /// Cap de l'appareil (0 si boussole indisponible : nord en haut).
  final double headingDegrees;

  /// Ami visé par la flèche (`null` = personne de localisé).
  final String? guidedId;
  final void Function(String memberId)? onSelect;

  /// Incrémenté à chaque demande envoyée (onde depuis le centre).
  final int pingTick;

  /// Texte sous le cadran quand personne n'est visé (défaut : « Recherche… »).
  final String? emptyLabel;

  const CompassView({
    super.key,
    required this.targets,
    this.headingDegrees = 0,
    this.guidedId,
    this.onSelect,
    this.pingTick = 0,
    this.emptyLabel,
  });

  @override
  State<CompassView> createState() => _CompassViewState();
}

class _CompassViewState extends State<CompassView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ping = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400), value: 1);

  @override
  void didUpdateWidget(CompassView old) {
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
    final font = DefaultTextStyle.of(context).style.fontFamily;
    final l = context.l10n;
    RadarTarget? guided;
    for (final t in widget.targets) {
      if (t.memberId == widget.guidedId) guided = t;
    }
    final guidedColor =
        guided == null ? p.textMuted : _colorOf(guided, brightness, p);
    final dial = AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = math.min(constraints.maxWidth, constraints.maxHeight);
          final rim = size / 2 - 16; // rayon des pastilles d'amis
          return SizedBox(
            width: size,
            height: size,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _ping,
                    builder: (context, _) => CustomPaint(
                      painter: _CompassPainter(
                        p: p,
                        fontFamily: font,
                        letters: [
                          l.compassN,
                          l.compassE,
                          l.compassS,
                          l.compassW
                        ],
                        headingDegrees: widget.headingDegrees,
                        arrowDegrees: guided?.angleDegrees,
                        arrowColor: guidedColor,
                        arrowHollow: guided != null &&
                            guided.freshnessSeconds > kStaleAfterSeconds,
                        ping: _ping.value,
                      ),
                    ),
                  ),
                ),
                // Pastilles des amis sur le pourtour.
                for (final t in widget.targets)
                  _marker(t, size, rim, brightness, p),
              ],
            ),
          );
        },
      ),
    );
    // Sous le cadran : distance (très lisible) + prénom + fraîcheur.
    final caption = guided == null
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(widget.emptyLabel ?? l.searching,
                style: TextStyle(color: p.textMuted, fontSize: 18)),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                distanceLabel(l, guided.distanceMeters),
                maxLines: 1,
                style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 48,
                    height: 1.05,
                    fontWeight: FontWeight.w800),
              ),
              _who(guided, guidedColor, p, l),
            ],
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: dial),
        const SizedBox(height: 10),
        caption,
      ],
    );
  }

  /// Un ami a sa couleur ; le rendez-vous (un endroit) est en couleur neutre
  /// pour ne ressembler à aucun ami.
  Color _colorOf(RadarTarget t, Brightness brightness, AppPalette p) => t.isPlace
      ? p.textPrimary
      : colorForMember(t.memberId, brightness: brightness);

  /// Prénom + âge de la position. Une position ancienne (l'ami a pu bouger)
  /// est signalée : horloge et âge en couleur d'alerte.
  Widget _who(RadarTarget t, Color color, AppPalette p, AppLocalizations l) {
    final stale = t.freshnessSeconds > kStaleAfterSeconds;
    final style =
        TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700);
    if (t.isPlace) {
      // Un endroit ne bouge pas : son nom suffit, sans âge.
      return Row(
        key: const ValueKey('guided-place'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag, size: 20, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(targetCaption(l, t),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (stale) ...[
          Icon(Icons.history, size: 20, color: p.warn),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: '${t.name} · '),
              TextSpan(
                  // Arrivé : « tout près » dit plus que l'âge de la position.
                  text: !stale && isVeryClose(t.distanceMeters)
                      ? l.veryClose
                      : ageLabel(l, t.freshnessSeconds),
                  style: stale ? TextStyle(color: p.warn) : null),
            ]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }

  Widget _marker(RadarTarget t, double size, double rim, Brightness brightness,
      AppPalette p) {
    final a = t.angleDegrees * math.pi / 180;
    final cx = size / 2 + rim * math.sin(a);
    final cy = size / 2 - rim * math.cos(a);
    final color = _colorOf(t, brightness, p);
    final guided = t.memberId == widget.guidedId;
    final stale = t.freshnessSeconds > kStaleAfterSeconds;
    final d = guided ? 26.0 : 20.0;
    // Rendez-vous : un drapeau dans une pastille, pas un point d'ami.
    final Widget dot = t.isPlace
        ? Container(
            width: d + 6,
            height: d + 6,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.radarFace,
              shape: BoxShape.circle,
              border: Border.all(color: color, width: guided ? 3 : 2),
            ),
            child: Icon(Icons.flag, size: d - 6, color: color),
          )
        : Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              color: stale ? p.radarFace : color,
              shape: BoxShape.circle,
              border: Border.all(
                  color: guided ? p.textPrimary : color,
                  width: guided ? 3 : (stale ? 3 : 0)),
            ),
          );
    const hit = 44.0; // zone tactile confortable
    return Positioned(
      left: cx - hit / 2,
      top: cy - hit / 2,
      width: hit,
      height: hit,
      child: Semantics(
        label: t.name,
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSelect == null
              ? null
              : () => widget.onSelect!(t.memberId),
          child: Center(child: dot),
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  final AppPalette p;
  final String? fontFamily;

  /// Lettres N, E, S, O dans la langue courante.
  final List<String> letters;
  final double headingDegrees;
  final double? arrowDegrees;
  final Color arrowColor;
  final bool arrowHollow;
  final double ping;

  _CompassPainter({
    required this.p,
    required this.fontFamily,
    required this.letters,
    required this.headingDegrees,
    required this.arrowDegrees,
    required this.arrowColor,
    required this.arrowHollow,
    required this.ping,
  });

  Offset _at(Offset c, double degrees, double r) {
    final a = degrees * math.pi / 180;
    return Offset(c.dx + r * math.sin(a), c.dy - r * math.cos(a));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final rOuter = size.width / 2 - 2;
    final rim = size.width / 2 - 16;
    final rTicks = rim - 22;

    canvas.drawCircle(c, rOuter, Paint()..color = p.radarFace);
    canvas.drawCircle(
        c,
        rim,
        Paint()
          ..color = p.radarRing
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);

    // Onde de demande.
    if (ping < 1) {
      canvas.drawCircle(
          c,
          rTicks * Curves.easeOut.transform(ping),
          Paint()
            ..color = p.accentSoft.withValues(alpha: 0.5 * (1 - ping))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3);
    }

    // Graduations + points cardinaux : tournent avec le téléphone.
    final tick = Paint()
      ..color = p.radarRing
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var deg = 0; deg < 360; deg += 30) {
      if (deg % 90 == 0) continue; // place des lettres
      final a = deg - headingDegrees;
      canvas.drawLine(_at(c, a, rTicks - 6), _at(c, a, rTicks + 6), tick);
    }
    for (var i = 0; i < 4; i++) {
      final deg = i * 90;
      final letter = letters[i];
      final north = deg == 0;
      final tp = TextPainter(
        text: TextSpan(
            text: letter,
            style: TextStyle(
                fontFamily: fontFamily,
                color: north ? p.textPrimary : p.textMuted,
                fontSize: north ? 18 : 14,
                fontWeight: north ? FontWeight.w800 : FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = _at(c, deg - headingDegrees, rTicks);
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    // Flèche vers l'ami visé : grande, au centre, on marche dans son sens.
    final deg = arrowDegrees;
    if (deg != null) {
      final u = size.width;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(deg * math.pi / 180);
      final path = Path()
        ..moveTo(0, -0.27 * u)
        ..lineTo(0.15 * u, 0.19 * u)
        ..lineTo(0, 0.10 * u)
        ..lineTo(-0.15 * u, 0.19 * u)
        ..close();
      final paint = Paint()
        ..color = arrowColor
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 12;
      // Position ancienne : flèche en contour seulement.
      canvas.drawPath(path, paint..style = PaintingStyle.stroke);
      if (!arrowHollow) {
        canvas.drawPath(path, paint..style = PaintingStyle.fill);
      }
      canvas.restore();
    } else {
      canvas.drawCircle(c, 6, Paint()..color = p.radarMark);
    }
  }

  @override
  bool shouldRepaint(covariant _CompassPainter old) =>
      !identical(old.p, p) ||
      old.letters.join() != letters.join() ||
      old.headingDegrees != headingDegrees ||
      old.arrowDegrees != arrowDegrees ||
      old.arrowColor != arrowColor ||
      old.arrowHollow != arrowHollow ||
      old.ping != ping;
}
