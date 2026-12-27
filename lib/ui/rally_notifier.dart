import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../app/log.dart';
import 'l10n.dart';
import 'models.dart';
import 'open_request.dart';

/// Texte de la notification d'un ralliement (logique pure, testée).
({String title, String body}) rallyNotificationText(
    AppLocalizations l, RallyEvent e) {
  final place = e.label.isEmpty ? l.meetingPoint : e.label;
  return (
    title: l.rallyNotifTitle(e.fromName.isEmpty ? e.groupName : e.fromName),
    body: '$place · ${e.groupName}',
  );
}

/// Numéro de notification : le même pour un même ralliement, afin que l'écran
/// et le service d'arrière-plan (qui le reçoivent tous deux) n'en affichent
/// qu'une.
///
/// Calcul fait main (FNV-1a) : `Object.hash` change d'un isolate à l'autre,
/// l'écran et le service n'obtiendraient pas le même numéro.
int rallyNotificationId(String groupId, int timestampMs) {
  var h = 0x811c9dc5;
  for (final b in '$groupId|$timestampMs'.codeUnits) {
    h = ((h ^ (b & 0xff)) * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}

/// Affiche une notification sonore quand un ami sonne le ralliement, et ouvre
/// la boussole du groupe quand on la touche. ADAPTATEUR DEVICE (Android).
///
/// Aucun serveur de notifications : le message arrive par le relais, chiffré,
/// et c'est le téléphone qui fabrique la notification. Il faut donc que l'app
/// soit ouverte ou que « Rester trouvable » tourne.
class RallyNotifier {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<void>? _ready;

  static bool get _supported => Platform.isAndroid;

  /// [handleTaps] : vrai côté écran (une notification touchée ouvre le
  /// groupe), faux dans le service d'arrière-plan.
  static Future<void> init({bool handleTaps = false}) =>
      _ready ??= _init(handleTaps);

  static Future<void> _init(bool handleTaps) async {
    if (!_supported) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_launcher_monochrome')),
        onDidReceiveNotificationResponse: handleTaps
            ? (r) {
                final id = r.payload;
                if (id != null && id.isNotEmpty) openGroupRequest.value = id;
              }
            : null,
      );
      if (!handleTaps) return;
      // App lancée EN touchant la notification.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final id = launch?.notificationResponse?.payload;
      if (launch?.didNotificationLaunchApp == true &&
          id != null &&
          id.isNotEmpty) {
        openGroupRequest.value = id;
      }
    } catch (e) {
      logWarn('notifications de ralliement', e);
    }
  }

  /// Ralliement annulé (rendez-vous supprimé) : retire sa notification si
  /// elle est encore affichée.
  static Future<void> cancel(String groupId, int timestampMs) async {
    if (!_supported) return;
    try {
      await init();
      await _plugin.cancel(id: rallyNotificationId(groupId, timestampMs));
    } catch (err) {
      logWarn('retrait de la notification de ralliement', err);
    }
  }

  static Future<void> show(RallyEvent e) async {
    if (!_supported) return;
    try {
      await init();
      final l = deviceL10n();
      final text = rallyNotificationText(l, e);
      await _plugin.show(
        id: rallyNotificationId(e.groupId, e.timestampMs),
        title: text.title,
        body: text.body,
        payload: e.groupId,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'fl_rally',
            l.rallyChannel,
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.message,
            onlyAlertOnce: true,
            autoCancel: true,
          ),
        ),
      );
    } catch (err) {
      logWarn('notification de ralliement', err);
    }
  }
}
