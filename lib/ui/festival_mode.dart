import 'dart:io';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'festival_deadline.dart';
import 'festival_task_handler.dart';
import 'l10n.dart';

/// Contrôle le service avant-plan « Rester trouvable » (nommé « mode festival »
/// dans le code, nom d'origine) : rend l'appareil
/// localisable même appli en arrière-plan. ADAPTATEUR DEVICE (Android d'abord).
class FestivalMode {
  /// À appeler une fois au démarrage (avant tout start/stop).
  static void init() {
    final l = deviceL10n(); // hors écran : langue du téléphone
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'fl_festival',
        channelName: l.stayFindable,
        channelDescription: l.notifChannelDesc,
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        // Réveille onRepeatEvent toutes les 30 s pour reconnecter si besoin.
        eventAction: ForegroundTaskEventAction.repeat(30000),
        // Relance le service après un redémarrage du téléphone et après une
        // mise à jour de l'app, s'il était actif (fiabilité, #4).
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  /// Demande les permissions (localisation « tout le temps » + notification) puis
  /// démarre le service. Renvoie false si une permission manque ou hors mobile.
  static Future<bool> start() async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;

    // 1) Localisation : « pendant l'utilisation » suffit. Un service avant-plan
    //    de type `location` peut lire le GPS tant qu'il tourne ; Android ne
    //    propose de toute façon pas « tout le temps » via le dialogue runtime
    //    (ça se fait dans les réglages système, optionnel pour plus de fiabilité).
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      return false;
    }

    // 2) Notification (obligatoire pour un service avant-plan).
    final notif = await FlutterForegroundTask.requestNotificationPermission();
    if (notif != NotificationPermission.granted) return false;

    // 3) Heure d'arrêt, écrite AVANT le démarrage : le service la lit en
    //    démarrant. Elle reprend la dernière durée choisie.
    final prefs = await SharedPreferences.getInstance();
    await _writeUntil(
        prefs,
        festivalUntil(DateTime.now().millisecondsSinceEpoch,
            prefs.getInt(kFestivalDurationKey) ?? 0));

    // 4) Démarrage du service.
    final ok = await _startService();
    if (ok) {
      await _setEnabled(true); // mémorise l'intention (relance au démarrage)
    } else {
      await _writeUntil(prefs, null);
    }
    return ok;
  }

  static Future<void> _writeUntil(SharedPreferences prefs, int? untilMs) async {
    if (untilMs == null) {
      await prefs.remove(kFestivalUntilKey);
    } else {
      await prefs.setInt(kFestivalUntilKey, untilMs);
    }
  }

  /// Heure d'arrêt automatique en cours (`null` = sans limite).
  static Future<int?> untilMs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload(); // le service a pu l'effacer en s'arrêtant
    return prefs.getInt(kFestivalUntilKey);
  }

  /// Dernière durée choisie, en minutes (0 = sans limite).
  static Future<int> durationMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(kFestivalDurationKey) ?? 0;
  }

  /// Choisit la durée. Si le mode tourne, l'heure d'arrêt repart de
  /// maintenant et le service en est prévenu.
  static Future<void> setDuration(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(kFestivalDurationKey, minutes);
    if (!Platform.isAndroid && !Platform.isIOS) return;
    if (!await FlutterForegroundTask.isRunningService) return;
    await _writeUntil(prefs,
        festivalUntil(DateTime.now().millisecondsSinceEpoch, minutes));
    try {
      FlutterForegroundTask.sendDataToTask(kFestivalDeadline);
    } catch (_) {
      // service arrêté entre-temps : rien à prévenir
    }
  }

  static Future<bool> _startService() async {
    final result = await FlutterForegroundTask.startService(
      notificationTitle: 'FriendsLocalizer',
      notificationText: deviceL10n().notifText,
      callback: startFestivalTask,
    );
    return result is ServiceRequestSuccess;
  }

  static Future<void> stop() async {
    await _setEnabled(false);
    await _writeUntil(await SharedPreferences.getInstance(), null);
    if (!await FlutterForegroundTask.isRunningService) return;
    await FlutterForegroundTask.stopService();
  }

  static Future<bool> isOn() => FlutterForegroundTask.isRunningService;

  /// Demande au service d'arrière-plan de recharger groupes et réglages (après
  /// un changement fait à l'écran). Sans effet s'il ne tourne pas.
  static void notifyReload() {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      FlutterForegroundTask.sendDataToTask(kFestivalReload);
    } catch (_) {
      // service arrêté : rien à prévenir
    }
  }

  static const String _kEnabledKey = kFestivalEnabledKey;

  static Future<void> _setEnabled(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnabledKey, v);
  }

  /// À appeler au démarrage de l'app : si le mode festival était actif avant de
  /// quitter (et les permissions toujours accordées), relance le service pour
  /// rester localisable sans nouvelle manipulation. Ne bloque jamais le lancement.
  static Future<void> restoreIfEnabled() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload(); // le service a pu s'arrêter tout seul (durée)
      if (prefs.getBool(_kEnabledKey) != true) return;
      if (await FlutterForegroundTask.isRunningService) return; // déjà actif
      // Durée écoulée pendant que tout était éteint : on ne relance pas.
      if (festivalExpired(prefs.getInt(kFestivalUntilKey),
          DateTime.now().millisecondsSinceEpoch)) {
        await prefs.setBool(_kEnabledKey, false);
        await prefs.remove(kFestivalUntilKey);
        return;
      }
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return; // permission retirée entre-temps : on n'insiste pas
      }
      await _startService();
    } catch (_) {
      // toute erreur ici ne doit pas empêcher l'app de démarrer
    }
  }

  /// La localisation est-elle accordée « tout le temps » (arrière-plan) ?
  static Future<bool> isAlways() async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    return await Geolocator.checkPermission() == LocationPermission.always;
  }

  /// Tente de passer la localisation en « tout le temps ».
  ///
  /// Renvoie true si c'est déjà/maintenant accordé. Sinon (cas courant sur
  /// Android 11+, où le système ne propose pas « tout le temps » en pop-up),
  /// ouvre les réglages de l'app pour que l'utilisateur le coche à la main et
  /// renvoie false (action en attente côté utilisateur).
  static Future<bool> requestAlways() async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.always) return true;
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return false;
    }
    // whileInUse accordé : tente l'escalade vers « tout le temps » (inline sur
    // Android 10, sinon il faut passer par les réglages système).
    perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.always) return true;
    await Geolocator.openAppSettings();
    return false;
  }

  /// L'app est-elle exemptée d'optimisation batterie ? (true = pas de bridage,
  /// donc le service avant-plan ne sera pas tué par l'économie de batterie.)
  static Future<bool> isBatteryUnrestricted() async {
    if (!Platform.isAndroid) return true; // notion Android uniquement
    try {
      return await FlutterForegroundTask.isIgnoringBatteryOptimizations;
    } catch (_) {
      return true; // en cas de doute, ne pas afficher d'alerte inutile
    }
  }

  /// Demande l'exemption d'optimisation batterie (pop-up système). C'est le
  /// principal levier de fiabilité : sans ça, certains fabricants coupent le
  /// service en arrière-plan au bout de quelques minutes.
  static Future<void> requestBatteryUnrestricted() async {
    if (!Platform.isAndroid) return;
    try {
      await FlutterForegroundTask.requestIgnoreBatteryOptimization();
    } catch (_) {
      // certains appareils n'autorisent pas la pop-up : on ouvre les réglages
      try {
        await FlutterForegroundTask.openIgnoreBatteryOptimizationSettings();
      } catch (_) {}
    }
  }

  /// Les notifications sont-elles autorisées ? (Sans elles, Android refuse le
  /// service d'arrière-plan.)
  static Future<bool> notificationsGranted() async {
    if (!Platform.isAndroid && !Platform.isIOS) return true;
    try {
      return await FlutterForegroundTask.checkNotificationPermission() ==
          NotificationPermission.granted;
    } catch (_) {
      return true;
    }
  }

  static Future<void> requestNotifications() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    final r = await FlutterForegroundTask.requestNotificationPermission();
    if (r != NotificationPermission.granted) {
      await Geolocator.openAppSettings(); // refus définitif : réglages de l'app
    }
  }

  /// La localisation du téléphone (GPS) est-elle allumée ?
  static Future<bool> gpsOn() async {
    if (!Platform.isAndroid && !Platform.isIOS) return true;
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      return true;
    }
  }

  static Future<void> openGpsSettings() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;
    await Geolocator.openLocationSettings();
  }

  /// La localisation est-elle au moins accordée « pendant l'utilisation » ?
  static Future<bool> locationGranted() async {
    if (!Platform.isAndroid && !Platform.isIOS) return true;
    final p = await Geolocator.checkPermission();
    return p == LocationPermission.whileInUse || p == LocationPermission.always;
  }
}
