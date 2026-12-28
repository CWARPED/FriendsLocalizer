// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTagline => 'Finde deine Freunde in der Menge.';

  @override
  String get privacyLine =>
      'Verschlüsselte Standorte: Nur deine Freunde sehen sie.';

  @override
  String get yourName => 'Dein Vorname';

  @override
  String get start => 'Loslegen';

  @override
  String get myGroups => 'Meine Gruppen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get noGroupYet => 'Noch keine Gruppe';

  @override
  String get noGroupHint => 'Erstelle eine oder tritt einer bei.';

  @override
  String get create => 'Erstellen';

  @override
  String get join => 'Beitreten';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mitglieder',
      one: '$count Mitglied',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Bisher nur du';

  @override
  String get newGroup => 'Neue Gruppe';

  @override
  String get groupName => 'Gruppenname';

  @override
  String get inviteAfterHint => 'Deine Freunde lädst du gleich danach ein.';

  @override
  String get joinGroupTitle => 'Gruppe beitreten';

  @override
  String get scanQr => 'QR-Code scannen';

  @override
  String get scanQrUnavailable => 'QR scannen (hier keine Kamera)';

  @override
  String get orPasteLink => 'oder füge den erhaltenen Link ein';

  @override
  String get invalidInvite => 'Ungültige Einladung';

  @override
  String get groupJoined => 'Beigetreten';

  @override
  String get scanTitle => 'QR scannen';

  @override
  String get cameraDenied => 'Kamerazugriff verweigert';

  @override
  String get cameraUnavailable => 'Kamera nicht verfügbar';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get joinConfirmTitle => 'Gruppe beitreten?';

  @override
  String invitedBy(String name) {
    return 'Eingeladen von $name';
  }

  @override
  String get otherRelayWarning =>
      'Diese Gruppe nutzt ein anderes Relay. Der Beitritt ändert dein Relay: Deine bisherigen Gruppen sind dann nicht mehr erreichbar.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String inviteTitle(String group) {
    return 'In $group einladen';
  }

  @override
  String get inviteScanHint => 'Lass deinen Freund diesen QR scannen';

  @override
  String get shareLink => 'Link teilen';

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get linkCopied => 'Link kopiert';

  @override
  String get inviteWarning =>
      'Wer diesen Link hat, kann der Gruppe beitreten: Gib ihn nur deinen Freunden.';

  @override
  String get groupFallback => 'Gruppe';

  @override
  String get leaveGroupQuestion => 'Gruppe verlassen?';

  @override
  String get leaveGroupBody =>
      'Deine Freunde können dich hier nicht mehr orten.';

  @override
  String get leave => 'Verlassen';

  @override
  String get removeMember => 'Aus Gruppe entfernen';

  @override
  String removeMemberQuestion(String name) {
    return '$name entfernen?';
  }

  @override
  String get removeMemberBody =>
      'Verschwindet bei allen aus der Liste. Öffnet die Person die App wieder, ist sie zurück.';

  @override
  String get removeAction => 'Entfernen';

  @override
  String get viewInvite => 'Einladung anzeigen';

  @override
  String get leaveGroup => 'Gruppe verlassen';

  @override
  String get me => 'ich';

  @override
  String get addMembers => 'Mitglieder hinzufügen';

  @override
  String get back => 'Zurück';

  @override
  String get members => 'Mitglieder';

  @override
  String get viewRadar => 'Radaransicht';

  @override
  String get viewCompass => 'Kompassansicht';

  @override
  String get stopGuidance => 'Führung beenden';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get follow5min => '5 min folgen';

  @override
  String stopWithTime(String time) {
    return 'Stopp $time';
  }

  @override
  String get aloneInGroup => 'Du bist allein in dieser Gruppe.';

  @override
  String get inviteFriends => 'Freunde einladen';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Freunde · $count angezeigt',
      one: 'Freunde · $count angezeigt',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'warte…';

  @override
  String get searching => 'Suche…';

  @override
  String get nobodyToFind => 'Niemand zu finden';

  @override
  String get justNow => 'jetzt';

  @override
  String secondsAgo(int n) {
    return 'vor $n s';
  }

  @override
  String minutesAgo(int n) {
    return 'vor $n min';
  }

  @override
  String hoursAgo(int n) {
    return 'vor $n h';
  }

  @override
  String distanceMeters(String n) {
    return '$n m';
  }

  @override
  String distanceKm(String n) {
    return '$n km';
  }

  @override
  String get compassUnavailable => 'Kompass nicht verfügbar – Norden ist oben';

  @override
  String get compassUnreliable =>
      'Kompass ungenau – kalibriere ihn (Achterbewegung)';

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'O';

  @override
  String get compassS => 'S';

  @override
  String get compassW => 'W';

  @override
  String get relayConnected => 'Verbunden';

  @override
  String get relayConnecting => 'Verbinde…';

  @override
  String get relayOffline => 'Offline';

  @override
  String get relayNotConfigured => 'Relay fehlt';

  @override
  String get relayAlertNone =>
      'Kein Relay. Scanne eine Einladung oder gib die Adresse ein.';

  @override
  String get relayAlertOffline =>
      'Relay nicht erreichbar. Neuer Versuch automatisch.';

  @override
  String get stayFindable => 'Auffindbar bleiben';

  @override
  String get stayFindableOff => 'Auch bei Bildschirm aus';

  @override
  String get stayFindableOn => 'Freunde finden dich, Bildschirm aus';

  @override
  String get stayFindableNeedPerms =>
      'Erlaube Standort und Benachrichtigungen, um auffindbar zu bleiben.';

  @override
  String get allReady => 'Alles bereit';

  @override
  String get gpsOff => 'GPS ist aus';

  @override
  String get turnOn => 'Einschalten';

  @override
  String get locationDenied => 'Standort verweigert';

  @override
  String get allow => 'Erlauben';

  @override
  String get locationAlways => 'Standort: Wähle „Immer zulassen“';

  @override
  String get adjust => 'Ändern';

  @override
  String get notificationsBlocked => 'Benachrichtigungen blockiert';

  @override
  String get batteryRestricted => 'Akku: Android kann die App beenden';

  @override
  String get fix => 'Beheben';

  @override
  String get notifText => 'Deine Freunde können dich finden';

  @override
  String get notifChannelDesc => 'Hält dich für deine Freunde auffindbar.';

  @override
  String get settingsProfile => 'Profil';

  @override
  String get myName => 'Mein Vorname';

  @override
  String get nameSaved => 'Name gespeichert';

  @override
  String get relaySaved => 'Relay gespeichert';

  @override
  String get positionSaved => 'Standort gespeichert';

  @override
  String get settingsConnection => 'Verbindung';

  @override
  String get relayAddress => 'Relay-Adresse';

  @override
  String get save => 'Speichern';

  @override
  String get relayHint =>
      'Nichts einzustellen: Eine Einladung ändert es bei Bedarf.';

  @override
  String get bluetoothTitle => 'Bluetooth zwischen Handys';

  @override
  String get bluetoothSubtitle => 'Experimentell, ohne Netz';

  @override
  String get settingsPositionDesktop => 'Mein Standort (Computer)';

  @override
  String get latitude => 'Breitengrad';

  @override
  String get longitude => 'Längengrad';

  @override
  String get settingsHelp => 'Hilfe';

  @override
  String get replayTutorial => 'Tutorial erneut ansehen';

  @override
  String updateAvailable(String version) {
    return 'Version $version verfügbar';
  }

  @override
  String get install => 'Installieren';

  @override
  String get later => 'Später';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get checkUpdate => 'Prüfen';

  @override
  String get upToDate => 'Du hast die neueste Version';

  @override
  String get settingsTheme => 'Design';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String autoStopAt(String time) {
    return 'Endet um $time';
  }

  @override
  String get noTimeLimit => 'Ohne Limit';

  @override
  String get change => 'Ändern';

  @override
  String get stayFindableFor => 'Auffindbar bleiben für';

  @override
  String hoursShort(int n) {
    return '$n Std.';
  }

  @override
  String get otherDuration => 'Andere …';

  @override
  String get durationHours => 'Anzahl Stunden';

  @override
  String get meetingPoint => 'Treffpunkt';

  @override
  String get meetingPointExplain =>
      'Setze eine Markierung dort, wo du bist. Der Kompass deiner Freunde kann darauf zeigen.';

  @override
  String get meetingPointName => 'Name (optional)';

  @override
  String get meetingPointHint => 'Zelt, Auto …';

  @override
  String get meetingPointSetHere => 'Hier setzen';

  @override
  String get meetingPointRemove => 'Löschen';

  @override
  String meetingPointBy(String name) {
    return 'gesetzt von $name';
  }

  @override
  String get positionUnavailable => 'Standort nicht verfügbar';

  @override
  String get rally => 'Alle zusammenrufen';

  @override
  String get rallySent => 'Sammelruf gesendet';

  @override
  String get rallyNotSent => 'Offline: nicht gesendet';

  @override
  String rallyNotifTitle(String name) {
    return '$name ruft alle zusammen';
  }

  @override
  String get rallyChannel => 'Sammelruf';

  @override
  String get rallyMine => 'Du hast alle gerufen';

  @override
  String get rallyYes => 'Ich komme';

  @override
  String get rallyNo => 'Ich komme nicht';

  @override
  String rallyComing(String name) {
    return '$name kommt';
  }

  @override
  String rallyNotComing(String name) {
    return '$name kommt nicht';
  }

  @override
  String get veryClose => 'ganz nah';

  @override
  String get skip => 'Überspringen';

  @override
  String get next => 'Weiter';

  @override
  String get letsGo => 'Los geht\'s';

  @override
  String get tuto1Title => 'Folge dem Pfeil';

  @override
  String get tuto1Body =>
      'Tippe auf eine Gruppe: Der Kompass zeigt zu deinem nächsten Freund, mit Entfernung. Tippe auf einen anderen Namen, um den Freund zu wechseln.';

  @override
  String get tuto2Title => 'Lade deine Freunde ein';

  @override
  String get tuto2Body =>
      'Erstelle eine Gruppe und zeig ihren QR-Code. Deine Freunde scannen ihn und sind drin, ganz ohne Einstellungen.';

  @override
  String get tuto3Title => 'Bleib auffindbar';

  @override
  String get tuto3Body =>
      'Aktiviere „Auffindbar bleiben“: Freunde finden dich auch bei ausgeschaltetem Bildschirm, so lange du willst. Stört eine Handy-Einstellung, sagt dir die App, welche.';

  @override
  String get tuto4Title => 'Nur unter euch';

  @override
  String get tuto4Body =>
      'Dein Standort ist verschlüsselt: Nur Gruppenmitglieder können ihn lesen. Er wird nur gesendet, wenn ein Freund danach fragt.';

  @override
  String get tuto5Title => 'Macht einen Treffpunkt aus';

  @override
  String get tuto5Body =>
      'Tippe auf die Fahne, um dort, wo du bist, einen Treffpunkt zu setzen. Die Glocke ruft alle dorthin: Deine Freunde antworten, ob sie kommen.';
}
