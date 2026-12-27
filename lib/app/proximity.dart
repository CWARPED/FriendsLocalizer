/// Alerte de proximité : prévenir (vibration) au moment où l'on arrive tout
/// près de la cible de la boussole, pour ne pas marcher les yeux sur l'écran.
/// Logique pure.
library;

/// En dessous de cette distance (mètres), on est « tout près ». Le GPS d'un
/// téléphone est précis à 5-10 m : plus bas, l'alerte serait aléatoire.
const double kNearMeters = 20;

/// Il faut s'éloigner au-delà de cette distance pour que l'alerte puisse
/// resservir (évite de vibrer en boucle quand le GPS tremble autour du seuil).
const double kNearRearmMeters = 35;

bool isVeryClose(double meters) => meters < kNearMeters;

/// Dit quand vibrer. Lui donner à chaque mise à jour la cible visée et sa
/// distance.
class ProximityTrigger {
  String? _target;

  /// Vrai quand l'alerte peut se déclencher : on a vu la cible plus loin.
  bool _armed = false;

  /// Vrai après une alerte : il faut alors s'éloigner franchement
  /// ([kNearRearmMeters]) avant la suivante.
  bool _fired = false;

  /// Renvoie vrai UNE fois, quand on passe de « loin » à « tout près » de
  /// [targetId].
  bool update(String? targetId, double? meters) {
    if (targetId != _target) {
      _target = targetId;
      _armed = false; // nouvelle cible : il faut d'abord la voir plus loin
      _fired = false;
    }
    if (targetId == null || meters == null) return false;
    if (!isVeryClose(meters)) {
      if (!_fired || meters >= kNearRearmMeters) {
        _armed = true;
        _fired = false;
      }
      return false;
    }
    if (!_armed) return false; // déjà tout près : on ne vient pas d'arriver
    _armed = false;
    _fired = true;
    return true;
  }
}
