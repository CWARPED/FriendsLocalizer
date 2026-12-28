// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTagline => 'Vind je vrienden terug in de menigte.';

  @override
  String get privacyLine =>
      'Versleutelde locaties: alleen je vrienden zien ze.';

  @override
  String get yourName => 'Je voornaam';

  @override
  String get start => 'Beginnen';

  @override
  String get myGroups => 'Mijn groepen';

  @override
  String get settings => 'Instellingen';

  @override
  String get noGroupYet => 'Nog geen groepen';

  @override
  String get noGroupHint =>
      'Maak er een aan of sluit je aan bij die van een vriend.';

  @override
  String get create => 'Aanmaken';

  @override
  String get join => 'Deelnemen';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leden',
      one: '1 lid',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Voorlopig alleen jij';

  @override
  String get newGroup => 'Nieuwe groep';

  @override
  String get groupName => 'Groepsnaam';

  @override
  String get inviteAfterHint => 'Daarna nodig je meteen je vrienden uit.';

  @override
  String get joinGroupTitle => 'Deelnemen aan een groep';

  @override
  String get scanQr => 'QR-code scannen';

  @override
  String get scanQrUnavailable => 'QR scannen (geen camera beschikbaar)';

  @override
  String get orPasteLink => 'of plak de ontvangen link';

  @override
  String get invalidInvite => 'Ongeldige uitnodiging';

  @override
  String get groupJoined => 'Je zit in de groep';

  @override
  String get scanTitle => 'QR scannen';

  @override
  String get cameraDenied => 'Camera geweigerd';

  @override
  String get cameraUnavailable => 'Camera niet beschikbaar';

  @override
  String get retry => 'Opnieuw';

  @override
  String get joinConfirmTitle => 'Deelnemen aan de groep?';

  @override
  String invitedBy(String name) {
    return 'Uitgenodigd door $name';
  }

  @override
  String get otherRelayWarning =>
      'Deze groep gebruikt een andere relay. Als je deelneemt, verandert je relay: je huidige groepen zijn dan niet meer bereikbaar.';

  @override
  String get cancel => 'Annuleren';

  @override
  String inviteTitle(String group) {
    return 'Uitnodigen voor $group';
  }

  @override
  String get inviteScanHint => 'Laat je vriend deze QR scannen';

  @override
  String get shareLink => 'Link delen';

  @override
  String get copyLink => 'Link kopiëren';

  @override
  String get linkCopied => 'Link gekopieerd';

  @override
  String get inviteWarning =>
      'Wie deze link heeft, kan in de groep: geef hem alleen aan je vrienden.';

  @override
  String get groupFallback => 'Groep';

  @override
  String get leaveGroupQuestion => 'Groep verlaten?';

  @override
  String get leaveGroupBody => 'Je vrienden kunnen je hier niet meer vinden.';

  @override
  String get leave => 'Verlaten';

  @override
  String get removeMember => 'Uit groep verwijderen';

  @override
  String removeMemberQuestion(String name) {
    return '$name verwijderen?';
  }

  @override
  String get removeMemberBody =>
      'Verdwijnt bij iedereen uit de lijst. Opent diegene de app weer, dan is die terug.';

  @override
  String get removeAction => 'Verwijderen';

  @override
  String get viewInvite => 'Uitnodiging bekijken';

  @override
  String get leaveGroup => 'Groep verlaten';

  @override
  String get me => 'ik';

  @override
  String get addMembers => 'Leden toevoegen';

  @override
  String get back => 'Terug';

  @override
  String get members => 'Leden';

  @override
  String get viewRadar => 'Radarweergave';

  @override
  String get viewCompass => 'Kompasweergave';

  @override
  String get stopGuidance => 'Navigatie stoppen';

  @override
  String get refresh => 'Vernieuwen';

  @override
  String get follow5min => 'Volg 5 min';

  @override
  String stopWithTime(String time) {
    return 'Stop $time';
  }

  @override
  String get aloneInGroup => 'Je bent alleen in deze groep.';

  @override
  String get inviteFriends => 'Vrienden uitnodigen';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vrienden · $count getoond',
      one: 'Vrienden · 1 getoond',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'wachten…';

  @override
  String get searching => 'Zoeken…';

  @override
  String get nobodyToFind => 'Niemand te vinden';

  @override
  String get justNow => 'zojuist';

  @override
  String secondsAgo(int n) {
    return '$n s geleden';
  }

  @override
  String minutesAgo(int n) {
    return '$n min geleden';
  }

  @override
  String hoursAgo(int n) {
    return '$n u geleden';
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
  String get compassUnavailable => 'Kompas niet beschikbaar — noorden boven';

  @override
  String get compassUnreliable =>
      'Kompas onbetrouwbaar — kalibreer het (beweging in een 8)';

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'O';

  @override
  String get compassS => 'Z';

  @override
  String get compassW => 'W';

  @override
  String get relayConnected => 'Verbonden';

  @override
  String get relayConnecting => 'Verbinden…';

  @override
  String get relayOffline => 'Offline';

  @override
  String get relayNotConfigured => 'Relay niet ingesteld';

  @override
  String get relayAlertNone =>
      'Geen relay. Scan een uitnodiging of voer het adres in.';

  @override
  String get relayAlertOffline =>
      'Relay onbereikbaar. Er wordt automatisch opnieuw geprobeerd.';

  @override
  String get stayFindable => 'Vindbaar blijven';

  @override
  String get stayFindableOff => 'Ook met het scherm uit';

  @override
  String get stayFindableOn => 'Vrienden vinden je, scherm uit';

  @override
  String get stayFindableNeedPerms =>
      'Sta locatie en meldingen toe om vindbaar te blijven.';

  @override
  String get allReady => 'Alles is klaar';

  @override
  String get gpsOff => 'GPS staat uit';

  @override
  String get turnOn => 'Aanzetten';

  @override
  String get locationDenied => 'Locatie geweigerd';

  @override
  String get allow => 'Toestaan';

  @override
  String get locationAlways => 'Locatie: kies ‘Altijd toestaan’';

  @override
  String get adjust => 'Aanpassen';

  @override
  String get notificationsBlocked => 'Meldingen geblokkeerd';

  @override
  String get batteryRestricted => 'Batterij: Android kan de app stoppen';

  @override
  String get fix => 'Oplossen';

  @override
  String get notifText => 'Je vrienden kunnen je vinden';

  @override
  String get notifChannelDesc => 'Houdt je vindbaar voor je vrienden.';

  @override
  String get settingsProfile => 'Profiel';

  @override
  String get myName => 'Mijn voornaam';

  @override
  String get nameSaved => 'Voornaam opgeslagen';

  @override
  String get relaySaved => 'Relay opgeslagen';

  @override
  String get positionSaved => 'Locatie opgeslagen';

  @override
  String get settingsConnection => 'Verbinding';

  @override
  String get relayAddress => 'Adres van de relay';

  @override
  String get save => 'Opslaan';

  @override
  String get relayHint =>
      'Niets in te stellen: een uitnodiging past het zo nodig aan.';

  @override
  String get bluetoothTitle => 'Bluetooth tussen telefoons';

  @override
  String get bluetoothSubtitle => 'Experimenteel, zonder netwerk';

  @override
  String get settingsPositionDesktop => 'Mijn locatie (computer)';

  @override
  String get latitude => 'Breedtegraad';

  @override
  String get longitude => 'Lengtegraad';

  @override
  String get settingsHelp => 'Hulp';

  @override
  String get replayTutorial => 'Uitleg opnieuw bekijken';

  @override
  String updateAvailable(String version) {
    return 'Versie $version beschikbaar';
  }

  @override
  String get install => 'Installeren';

  @override
  String get later => 'Later';

  @override
  String appVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get checkUpdate => 'Controleren';

  @override
  String get upToDate => 'Je hebt de nieuwste versie';

  @override
  String get settingsTheme => 'Thema';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String autoStopAt(String time) {
    return 'Stopt om $time';
  }

  @override
  String get noTimeLimit => 'Geen limiet';

  @override
  String get change => 'Wijzigen';

  @override
  String get stayFindableFor => 'Vindbaar blijven voor';

  @override
  String hoursShort(int n) {
    return '$n u';
  }

  @override
  String get otherDuration => 'Anders…';

  @override
  String get durationHours => 'Aantal uren';

  @override
  String get meetingPoint => 'Trefpunt';

  @override
  String get meetingPointExplain =>
      'Zet een markering waar je nu bent. Het kompas van je vrienden kan ernaar wijzen.';

  @override
  String get meetingPointName => 'Naam (optioneel)';

  @override
  String get meetingPointHint => 'Tent, auto…';

  @override
  String get meetingPointSetHere => 'Hier zetten';

  @override
  String get meetingPointRemove => 'Verwijderen';

  @override
  String meetingPointBy(String name) {
    return 'gezet door $name';
  }

  @override
  String get positionUnavailable => 'Positie niet beschikbaar';

  @override
  String get rally => 'Iedereen oproepen';

  @override
  String get rallySent => 'Oproep verstuurd';

  @override
  String get rallyNotSent => 'Offline: niet verstuurd';

  @override
  String rallyNotifTitle(String name) {
    return '$name roept iedereen op';
  }

  @override
  String get rallyChannel => 'Oproep';

  @override
  String get rallyMine => 'Je hebt iedereen opgeroepen';

  @override
  String get rallyYes => 'Ik kom';

  @override
  String get rallyNo => 'Ik kom niet';

  @override
  String rallyComing(String name) {
    return '$name komt eraan';
  }

  @override
  String rallyNotComing(String name) {
    return '$name komt niet';
  }

  @override
  String get veryClose => 'vlakbij';

  @override
  String get skip => 'Overslaan';

  @override
  String get next => 'Volgende';

  @override
  String get letsGo => 'Aan de slag';

  @override
  String get tuto1Title => 'Volg de pijl';

  @override
  String get tuto1Body =>
      'Tik op een groep: het kompas wijst naar je dichtstbijzijnde vriend, met de afstand. Tik op een andere naam om van vriend te wisselen.';

  @override
  String get tuto2Title => 'Nodig je vrienden uit';

  @override
  String get tuto2Body =>
      'Maak een groep aan en toon de QR-code. Je vrienden scannen hem en zitten in de groep, zonder iets in te stellen.';

  @override
  String get tuto3Title => 'Blijf vindbaar';

  @override
  String get tuto3Body =>
      'Zet ‘Vindbaar blijven’ aan: je vrienden vinden je ook met het scherm uit, zo lang als jij kiest. Zit een telefooninstelling in de weg, dan zegt de app welke.';

  @override
  String get tuto4Title => 'Alleen onder elkaar';

  @override
  String get tuto4Body =>
      'Je locatie is versleuteld: alleen groepsleden kunnen ze lezen. Ze wordt alleen verstuurd als een vriend erom vraagt.';

  @override
  String get tuto5Title => 'Spreek een trefpunt af';

  @override
  String get tuto5Body =>
      'Tik op de vlag om een trefpunt te zetten waar je nu bent. De bel roept iedereen erheen: je vrienden krijgen een melding en zeggen of ze komen.';
}
