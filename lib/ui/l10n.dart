import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

/// Langue de repli quand celle du téléphone n'est pas traduite.
const Locale kFallbackLocale = Locale('en');

/// Français : langue source, utilisée quand aucun contexte localisé n'existe
/// (widget monté seul dans un test).
final AppLocalizations _french = lookupAppLocalizations(const Locale('fr'));

extension L10nContext on BuildContext {
  /// Textes de l'app dans la langue courante.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? _french;
}

/// Choisit la langue de l'app : la première langue du téléphone que l'on sait
/// traduire (on compare le code de langue seul : `pt_BR` -> `pt`), sinon
/// l'anglais.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  final codes = {for (final l in supported) l.languageCode};
  for (final want in preferred ?? const <Locale>[]) {
    if (codes.contains(want.languageCode)) return Locale(want.languageCode);
  }
  return kFallbackLocale;
}

/// Textes hors de tout écran (notification du service) : langue du téléphone.
AppLocalizations deviceL10n() => lookupAppLocalizations(resolveAppLocale(
    PlatformDispatcher.instance.locales, AppLocalizations.supportedLocales));

/// Distance lisible : « 120 m », « 1,3 km » (séparateur décimal de la langue).
String distanceLabel(AppLocalizations l, double meters) {
  if (meters >= 1000) {
    return l.distanceKm(NumberFormat('0.0', l.localeName).format(meters / 1000));
  }
  return l.distanceMeters(meters.round().toString());
}

/// Âge d'une position : « à l'instant », « il y a 12 s », « il y a 3 min »…
String ageLabel(AppLocalizations l, int seconds) {
  if (seconds < 10) return l.justNow;
  if (seconds < 60) return l.secondsAgo(seconds);
  if (seconds < 3600) return l.minutesAgo(seconds ~/ 60);
  return l.hoursAgo(seconds ~/ 3600);
}
