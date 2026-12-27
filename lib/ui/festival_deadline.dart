/// Durée limitée de « Rester trouvable » : passé l'heure d'arrêt, le service
/// d'arrière-plan se coupe tout seul (batterie et vie privée : on ne reste pas
/// trouvable par oubli).
///
/// Logique pure, partagée par l'écran et le service d'arrière-plan.
library;

/// Durées proposées, en minutes (en plus de « Sans limite » = 0).
const List<int> kFestivalDurationsMin = [60, 240, 720, 1440];

/// Durée libre la plus longue acceptée (heures) : une semaine.
const int kFestivalMaxHours = 168;

/// Lit une durée libre saisie en heures entières ; `null` si elle n'est pas
/// entre 1 et [kFestivalMaxHours].
int? parseFestivalHours(String text) {
  final h = int.tryParse(text.trim());
  return h != null && h >= 1 && h <= kFestivalMaxHours ? h : null;
}

/// Préférence : heure d'arrêt (ms depuis 1970) ; absente = sans limite.
const String kFestivalUntilKey = 'festivalUntilMs';

/// Préférence : dernière durée choisie en minutes (0 = sans limite). Reprise
/// à chaque activation, pour ne pas reposer la question.
const String kFestivalDurationKey = 'festivalDurationMin';

/// Préférence : le mode doit-il tourner (relance au démarrage de l'app) ?
const String kFestivalEnabledKey = 'festivalModeEnabled';

/// Heure d'arrêt pour une durée choisie à [nowMs] ; `null` = sans limite.
int? festivalUntil(int nowMs, int minutes) =>
    minutes <= 0 ? null : nowMs + minutes * 60000;

/// Vrai quand l'heure d'arrêt est atteinte.
bool festivalExpired(int? untilMs, int nowMs) =>
    untilMs != null && nowMs >= untilMs;
