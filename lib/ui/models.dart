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
