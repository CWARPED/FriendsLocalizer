import 'geo.dart';
import 'heading.dart';

/// Une mesure de position avec sa précision.
class LocationFix {
  final GeoPoint point;
  final double accuracyMeters;

  /// Instant RÉEL de la mesure (ms epoch). `null` = mesurée à l'instant.
  /// Renseigné quand on renvoie une position ancienne (dernière connue), pour
  /// que l'ami qui la reçoit voie son vrai âge au lieu de « à l'instant ».
  final int? timestampMs;
  const LocationFix(this.point, this.accuracyMeters, {this.timestampMs});
}

/// Source de position GPS (abstraite : adaptateur réel = device).
///
/// `current()` peut renvoyer `null` quand aucune position fiable n'est
/// disponible (GPS coupé, permission refusée) : dans ce cas l'appli ne répond
/// pas à une demande de localisation plutôt que d'inventer une position.
abstract class LocationProvider {
  Future<LocationFix?> current();
}

/// Source de cap (boussole). Émet des mesures lissées et qualifiées.
abstract class HeadingProvider {
  Stream<HeadingReading> readings();
}
