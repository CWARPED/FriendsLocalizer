import 'dart:io';
import 'dart:ui' show DartPluginRegistrant;
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app/log.dart';
import '../net/url.dart';
import 'l10n.dart';
import 'models.dart';
import 'open_request.dart';
import 'rally_actions.dart';
import 'secure_store.dart';

/// Identifiants des boutons de la notification de ralliement.
const String kRallyYesAction = 'rally_yes';
const String kRallyNoAction = 'rally_no';

/// Texte de la notification « un ami a répondu à mon ralliement ».
({String title, String body}) rallyAnswerText(
    AppLocalizations l, RallyAnswerEvent e) {
  final who = e.fromName.isEmpty ? e.groupName : e.fromName;
  final place = e.label.isEmpty ? l.meetingPoint : e.label;
  return (
    title: e.coming ? l.rallyComing(who) : l.rallyNotComing(who),
    body: '$place · ${e.groupName}',
  );
}

/// Bouton « J'arrive » / « Je ne viens pas » touché sur la notification, app
/// fermée : Android lance cette fonction dans un isolate à part. Elle envoie
/// la réponse sans ouvrir l'app ; si rien ne part, elle le dit.
@pragma('vm:entry-point')
Future<void> rallyNotificationBackground(NotificationResponse r) async {
  final groupId = r.payload;
  final coming = switch (r.actionId) {
    kRallyYesAction => true,
    kRallyNoAction => false,
    _ => null,
  };
  if (groupId == null || groupId.isEmpty || coming == null) return;
  var sent = false;
  try {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    sent = await answerRallyFromNotification(
        await openStore(prefs, migrate: false), groupId, coming,
        defaultRelayUrl: kDefaultRelayUrl);
  } catch (e) {
    logWarn('réponse au ralliement depuis la notification', e);
  }
  if (!sent) await RallyNotifier.showNotSent(groupId);
}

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
int rallyNotificationId(String groupId, int timestampMs) =>
    _stableId('$groupId|$timestampMs');

/// Numéro de la notification « X a répondu » : un par personne et par
/// ralliement, pour qu'un changement d'avis remplace l'ancienne.
int rallyAnswerNotificationId(RallyAnswerEvent e) =>
    _stableId('${e.groupId}|${e.rallyTimestampMs}|${e.fromKey}');

int _stableId(String key) {
  var h = 0x811c9dc5;
  for (final b in key.codeUnits) {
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
        onDidReceiveBackgroundNotificationResponse:
            rallyNotificationBackground,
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
            // Répondre sans ouvrir l'app (voir rallyNotificationBackground).
            actions: [
              AndroidNotificationAction(kRallyYesAction, l.rallyYes),
              AndroidNotificationAction(kRallyNoAction, l.rallyNo),
            ],
          ),
        ),
      );
    } catch (err) {
      logWarn('notification de ralliement', err);
    }
  }

  static NotificationDetails _plain(AppLocalizations l) => NotificationDetails(
        android: AndroidNotificationDetails(
          'fl_rally',
          l.rallyChannel,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.message,
          onlyAlertOnce: true,
          autoCancel: true,
        ),
      );

  /// Un ami a répondu au ralliement que j'ai sonné.
  static Future<void> showAnswer(RallyAnswerEvent e) async {
    if (!_supported) return;
    try {
      await init();
      final l = deviceL10n();
      final text = rallyAnswerText(l, e);
      await _plugin.show(
          id: rallyAnswerNotificationId(e),
          title: text.title,
          body: text.body,
          payload: e.groupId,
          notificationDetails: _plain(l));
    } catch (err) {
      logWarn('notification de réponse au ralliement', err);
    }
  }

  /// La réponse donnée depuis la notification n'est pas partie : on le dit
  /// (toucher ouvre le groupe, où l'on peut répondre de nouveau).
  static Future<void> showNotSent(String groupId) async {
    if (!_supported) return;
    try {
      await init();
      final l = deviceL10n();
      await _plugin.show(
          id: _stableId('$groupId|notsent'),
          title: l.rallyNotSent,
          body: l.rally,
          payload: groupId,
          notificationDetails: _plain(l));
    } catch (err) {
      logWarn('notification de réponse non envoyée', err);
    }
  }
}
