import 'package:flutter/material.dart';

/// Jetons de couleur custom (au-delà du ColorScheme Material).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color screen;
  final Color card;
  final Color inset;
  final Color raised;
  final Color border;
  final Color textPrimary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color radarFace;
  final Color radarRing;
  final Color radarMark;

  /// États : tout va bien / attention.
  final Color ok;
  final Color warn;

  const AppPalette({
    required this.screen,
    required this.card,
    required this.inset,
    required this.raised,
    required this.border,
    required this.textPrimary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.radarFace,
    required this.radarRing,
    required this.radarMark,
    required this.ok,
    required this.warn,
  });

  @override
  AppPalette copyWith({
    Color? screen,
    Color? card,
    Color? inset,
    Color? raised,
    Color? border,
    Color? textPrimary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? radarFace,
    Color? radarRing,
    Color? radarMark,
    Color? ok,
    Color? warn,
  }) =>
      AppPalette(
        screen: screen ?? this.screen,
        card: card ?? this.card,
        inset: inset ?? this.inset,
        raised: raised ?? this.raised,
        border: border ?? this.border,
        textPrimary: textPrimary ?? this.textPrimary,
        textMuted: textMuted ?? this.textMuted,
        accent: accent ?? this.accent,
        accentSoft: accentSoft ?? this.accentSoft,
        radarFace: radarFace ?? this.radarFace,
        radarRing: radarRing ?? this.radarRing,
        radarMark: radarMark ?? this.radarMark,
        ok: ok ?? this.ok,
        warn: warn ?? this.warn,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      screen: l(screen, other.screen),
      card: l(card, other.card),
      inset: l(inset, other.inset),
      raised: l(raised, other.raised),
      border: l(border, other.border),
      textPrimary: l(textPrimary, other.textPrimary),
      textMuted: l(textMuted, other.textMuted),
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      radarFace: l(radarFace, other.radarFace),
      radarRing: l(radarRing, other.radarRing),
      radarMark: l(radarMark, other.radarMark),
      ok: l(ok, other.ok),
      warn: l(warn, other.warn),
    );
  }
}

const _darkPalette = AppPalette(
  screen: Color(0xFF0F1320),
  card: Color(0xFF1B2032),
  inset: Color(0xFF11151F),
  raised: Color(0xFF26314D),
  border: Color(0xFF2A3046),
  textPrimary: Color(0xFFE6E9F5),
  textMuted: Color(0xFF8A90A8),
  accent: Color(0xFF4A5A8F),
  accentSoft: Color(0xFFAEBFE8),
  radarFace: Color(0xFF121826),
  radarRing: Color(0xFF2C3650),
  radarMark: Color(0xFFDFE3EF),
  ok: Color(0xFF6FCF97),
  warn: Color(0xFFF2B95E),
);

// Clair : textes secondaires et accents assez foncés pour rester lisibles en
// plein soleil (contraste ≥ 4,5:1 sur les fonds de l'app).
const _lightPalette = AppPalette(
  screen: Color(0xFFFBFCFE),
  card: Color(0xFFF1F4FB),
  inset: Color(0xFFEEF1F8),
  raised: Color(0xFFE2E7F5),
  border: Color(0xFFC9D0E2),
  textPrimary: Color(0xFF1F2433),
  textMuted: Color(0xFF5E6880),
  accent: Color(0xFF3F5BB5),
  accentSoft: Color(0xFF3F5BB5),
  radarFace: Color(0xFFF7F9FD),
  radarRing: Color(0xFFC9D0E2),
  radarMark: Color(0xFF2B3040),
  ok: Color(0xFF1E7B46),
  warn: Color(0xFF8A5A00),
);

ThemeData _build(AppPalette p, Brightness brightness, String? fontFamily) {
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: brightness,
  ).copyWith(surface: p.screen, onSurface: p.textPrimary);
  final shape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: fontFamily,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.screen,
    appBarTheme: AppBarTheme(
      backgroundColor: p.screen,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.textPrimary,
      titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: p.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: shape,
          textStyle: TextStyle(
              fontFamily: fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: shape,
          side: BorderSide(color: p.border),
          textStyle: TextStyle(
              fontFamily: fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.inset,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.border)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.border)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dialogTheme: DialogThemeData(backgroundColor: p.card),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.card),
    extensions: [p],
  );
}

/// [fontFamily] : police imposée (sinon celle du système). Sert aux captures
/// d'écran de test, où la police par défaut n'est pas lisible.
ThemeData buildDarkTheme({String? fontFamily}) =>
    _build(_darkPalette, Brightness.dark, fontFamily);
ThemeData buildLightTheme({String? fontFamily}) =>
    _build(_lightPalette, Brightness.light, fontFamily);
