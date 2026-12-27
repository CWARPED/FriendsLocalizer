import 'festival_mode.dart';

/// Photo de tout ce dont le mode festival a besoin pour que tes amis te
/// trouvent écran éteint. Chaque `false` est un réglage du téléphone qui peut
/// te rendre introuvable sans prévenir.
class FestivalStatus {
  /// Le service d'arrière-plan tourne.
  final bool on;

  /// GPS du téléphone allumé.
  final bool gpsOn;

  /// Localisation accordée à l'app (au moins « pendant l'utilisation »).
  final bool locationGranted;

  /// Localisation accordée « tout le temps » (fiable écran éteint, et
  /// nécessaire pour redémarrer tout seul après un redémarrage du téléphone).
  final bool locationAlways;

  /// Notifications autorisées (obligatoire pour un service d'arrière-plan).
  final bool notifications;

  /// App exemptée de l'optimisation de batterie (sinon Android peut lui couper
  /// le réseau écran éteint).
  final bool batteryUnrestricted;

  /// Heure d'arrêt automatique (ms depuis 1970) ; `null` = sans limite.
  final int? untilMs;

  /// Durée choisie, en minutes (0 = sans limite).
  final int durationMinutes;

  const FestivalStatus({
    required this.on,
    this.gpsOn = true,
    this.locationGranted = true,
    this.locationAlways = true,
    this.notifications = true,
    this.batteryUnrestricted = true,
    this.untilMs,
    this.durationMinutes = 0,
  });

  bool get ready =>
      gpsOn &&
      locationGranted &&
      locationAlways &&
      notifications &&
      batteryUnrestricted;
}

/// Ce que la carte « mode festival » sait faire. Abstrait pour pouvoir tester
/// et capturer la carte sans téléphone.
abstract class FestivalController {
  Future<FestivalStatus> status();

  /// Démarre le mode (demande localisation + notifications). False si refusé.
  Future<bool> start();
  Future<void> stop();

  /// Choisit la durée (minutes ; 0 = sans limite). Si le mode tourne, l'heure
  /// d'arrêt repart de maintenant.
  Future<void> setDuration(int minutes);

  Future<void> fixGps();
  Future<void> fixLocation();
  Future<void> fixNotifications();
  Future<void> fixBattery();
}

/// Implémentation réelle (téléphone). ADAPTATEUR DEVICE.
class DeviceFestivalController implements FestivalController {
  const DeviceFestivalController();

  @override
  Future<FestivalStatus> status() async => FestivalStatus(
        on: await FestivalMode.isOn(),
        gpsOn: await FestivalMode.gpsOn(),
        locationGranted: await FestivalMode.locationGranted(),
        locationAlways: await FestivalMode.isAlways(),
        notifications: await FestivalMode.notificationsGranted(),
        batteryUnrestricted: await FestivalMode.isBatteryUnrestricted(),
        untilMs: await FestivalMode.untilMs(),
        durationMinutes: await FestivalMode.durationMinutes(),
      );

  @override
  Future<void> setDuration(int minutes) => FestivalMode.setDuration(minutes);

  @override
  Future<bool> start() => FestivalMode.start();

  @override
  Future<void> stop() => FestivalMode.stop();

  @override
  Future<void> fixGps() => FestivalMode.openGpsSettings();

  @override
  Future<void> fixLocation() => FestivalMode.requestAlways();

  @override
  Future<void> fixNotifications() => FestivalMode.requestNotifications();

  @override
  Future<void> fixBattery() => FestivalMode.requestBatteryUnrestricted();
}
