import '../app/geo.dart';

/// Rendez-vous d'un groupe, tel qu'affiché : un endroit vers lequel la
/// boussole peut pointer.
class MeetingSpot {
  final GeoPoint point;

  /// Nom libre (« Tente »…), éventuellement vide.
  final String label;

  /// Prénom de celui qui l'a posé ('' si inconnu).
  final String byName;
  final int timestampMs;
  const MeetingSpot(this.point, this.label, this.byName, this.timestampMs);
}

/// Un ami sonne le ralliement : « venez tous au rendez-vous ».
class RallyEvent {
  final String groupId;
  final String groupName;

  /// Prénom de celui qui appelle ('' si inconnu).
  final String fromName;

  /// Nom du rendez-vous ('' = sans nom).
  final String label;
  final int timestampMs;
  const RallyEvent({
    required this.groupId,
    required this.groupName,
    required this.fromName,
    required this.label,
    required this.timestampMs,
  });
}

/// Un membre répond au ralliement que J'AI sonné.
class RallyAnswerEvent {
  final String groupId;
  final String groupName;

  /// Prénom de celui qui répond ('' si inconnu).
  final String fromName;

  /// Vrai = « j'arrive », faux = « je ne viens pas ».
  final bool coming;

  /// Nom du rendez-vous ('' = sans nom).
  final String label;

  /// Instant du ralliement concerné, et clé publique (base64) de celui qui
  /// répond : identifient la notification, pour la remplacer s'il change d'avis.
  final int rallyTimestampMs;
  final String fromKey;
  const RallyAnswerEvent({
    required this.groupId,
    required this.groupName,
    required this.fromName,
    required this.coming,
    required this.label,
    required this.rallyTimestampMs,
    required this.fromKey,
  });
}

/// Ralliement en cours dans un groupe, tel qu'affiché : qui a sonné, et qui
/// a répondu quoi.
class RallyStatus {
  /// Prénom de celui qui a sonné ('' si inconnu).
  final String callerName;

  /// Nom du rendez-vous ('' = sans nom).
  final String label;
  final int timestampMs;

  /// Vrai si c'est moi qui ai sonné (je n'ai alors pas à répondre).
  final bool mine;

  /// Ma réponse : vrai = j'arrive, faux = je ne viens pas, null = pas encore.
  final bool? myAnswer;

  /// Prénoms des AUTRES membres qui viennent / ne viennent pas.
  final List<String> coming;
  final List<String> notComing;

  const RallyStatus({
    required this.callerName,
    required this.label,
    required this.timestampMs,
    required this.mine,
    this.myAnswer,
    this.coming = const [],
    this.notComing = const [],
  });
}

/// Préférence de thème de l'utilisateur.
enum AppThemeChoice { auto, light, dark }

/// État du lien avec le relais, tel qu'affiché à l'utilisateur.
enum RelayStatus {
  /// Aucune adresse de relais : rien ne peut fonctionner.
  notConfigured,
  connecting,
  connected,

  /// Relais injoignable (pas de réseau, adresse fausse, relais arrêté).
  offline,
}

class AppIdentity {
  final String name;
  final String memberId; // hex
  const AppIdentity(this.name, this.memberId);
}

class GroupSummary {
  final String id;
  final String name;
  final int memberCount;
  const GroupSummary(this.id, this.name, this.memberCount);
}

class GroupMember {
  final String memberId;
  final String name;
  const GroupMember(this.memberId, this.name);
}

class AppSettings {
  /// Adresse du relais (`wss://…`). Vide = non configuré.
  final String serverUrl;

  /// Maillage Bluetooth (expérimental, Android).
  final bool bluetoothEnabled;
  final double myLat;
  final double myLon;
  final AppThemeChoice themeMode;

  /// Vue de localisation : boussole (défaut) ou radar.
  final bool compassView;

  /// Version du tutoriel déjà vue (0 = jamais). Voir `kTutorialVersion`.
  final int tutorialSeen;

  const AppSettings({
    this.serverUrl = '',
    this.bluetoothEnabled = false,
    this.myLat = 0,
    this.myLon = 0,
    this.themeMode = AppThemeChoice.auto,
    this.compassView = true,
    this.tutorialSeen = 0,
  });

  AppSettings copyWith({
    String? serverUrl,
    bool? bluetoothEnabled,
    double? myLat,
    double? myLon,
    AppThemeChoice? themeMode,
    bool? compassView,
    int? tutorialSeen,
  }) =>
      AppSettings(
        serverUrl: serverUrl ?? this.serverUrl,
        bluetoothEnabled: bluetoothEnabled ?? this.bluetoothEnabled,
        myLat: myLat ?? this.myLat,
        myLon: myLon ?? this.myLon,
        themeMode: themeMode ?? this.themeMode,
        compassView: compassView ?? this.compassView,
        tutorialSeen: tutorialSeen ?? this.tutorialSeen,
      );
}
