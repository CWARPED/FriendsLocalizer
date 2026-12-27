import 'package:flutter/material.dart';

/// Palette douce assignée aux membres, pour fond SOMBRE.
const List<Color> kFriendColors = [
  Color(0xFFE8927C), // coral
  Color(0xFF6FB3A8), // teal
  Color(0xFF8AA0D8), // périwinkle
  Color(0xFFE0B36A), // ambre
  Color(0xFFB79CE8), // lavande
  Color(0xFF9CC4A0), // sauge
  Color(0xFFDDA0B4), // rose
  Color(0xFF7FB0C9), // bleu-gris
];

/// Mêmes teintes, foncées pour fond CLAIR (contraste ≥ 4,5:1, lisible dehors).
const List<Color> kFriendColorsOnLight = [
  Color(0xFFB4472E), // coral
  Color(0xFF1F7A6E), // teal
  Color(0xFF3F5BB5), // périwinkle
  Color(0xFF8A5A00), // ambre
  Color(0xFF7446C9), // lavande
  Color(0xFF3D7A45), // sauge
  Color(0xFFB03A68), // rose
  Color(0xFF2F6F8F), // bleu-gris
];

/// Couleur déterministe et stable pour un [memberId]. La teinte est la même
/// dans les deux thèmes ; seule sa luminosité s'adapte au fond.
Color colorForMember(String memberId,
    {Brightness brightness = Brightness.dark}) {
  var h = 0;
  for (final c in memberId.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  final palette =
      brightness == Brightness.dark ? kFriendColors : kFriendColorsOnLight;
  return palette[h % palette.length];
}

/// Couleur d'un membre adaptée au thème courant.
Color friendColor(BuildContext context, String memberId) =>
    colorForMember(memberId, brightness: Theme.of(context).brightness);
