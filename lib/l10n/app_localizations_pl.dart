// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTagline => 'Odszukaj znajomych w tłumie.';

  @override
  String get privacyLine =>
      'Pozycje są szyfrowane: widzą je tylko twoi znajomi.';

  @override
  String get yourName => 'Twoje imię';

  @override
  String get start => 'Zaczynamy';

  @override
  String get myGroups => 'Moje grupy';

  @override
  String get settings => 'Ustawienia';

  @override
  String get noGroupYet => 'Brak grup';

  @override
  String get noGroupHint => 'Utwórz grupę lub dołącz do znajomych.';

  @override
  String get create => 'Utwórz';

  @override
  String get join => 'Dołącz';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count członka',
      many: '$count członków',
      few: '$count członków',
      one: '$count członek',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Na razie tylko ty';

  @override
  String get newGroup => 'Nowa grupa';

  @override
  String get groupName => 'Nazwa grupy';

  @override
  String get inviteAfterHint => 'Znajomych zaprosisz zaraz potem.';

  @override
  String get joinGroupTitle => 'Dołącz do grupy';

  @override
  String get scanQr => 'Zeskanuj kod QR';

  @override
  String get scanQrUnavailable => 'Zeskanuj kod QR (brak aparatu)';

  @override
  String get orPasteLink => 'lub wklej otrzymany link';

  @override
  String get invalidInvite => 'Błędne zaproszenie';

  @override
  String get groupJoined => 'Jesteś w grupie';

  @override
  String get scanTitle => 'Skanuj kod QR';

  @override
  String get cameraDenied => 'Brak dostępu do aparatu';

  @override
  String get cameraUnavailable => 'Aparat niedostępny';

  @override
  String get retry => 'Ponów';

  @override
  String get joinConfirmTitle => 'Dołączyć do grupy?';

  @override
  String invitedBy(String name) {
    return 'Zaprasza: $name';
  }

  @override
  String get otherRelayWarning =>
      'Ta grupa korzysta z innego przekaźnika. Dołączenie zmieni twój przekaźnik: obecne grupy przestaną być dostępne.';

  @override
  String get cancel => 'Anuluj';

  @override
  String inviteTitle(String group) {
    return 'Zaproś do: $group';
  }

  @override
  String get inviteScanHint => 'Daj znajomemu zeskanować ten kod QR';

  @override
  String get shareLink => 'Wyślij link';

  @override
  String get copyLink => 'Kopiuj link';

  @override
  String get linkCopied => 'Skopiowano';

  @override
  String get inviteWarning =>
      'Każdy, kto ma ten link, może dołączyć do grupy: dawaj go tylko znajomym.';

  @override
  String get groupFallback => 'Grupa';

  @override
  String get leaveGroupQuestion => 'Opuścić grupę?';

  @override
  String get leaveGroupBody =>
      'Znajomi nie będą już mogli cię tu zlokalizować.';

  @override
  String get leave => 'Opuść';

  @override
  String get removeMember => 'Usuń z grupy';

  @override
  String removeMemberQuestion(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String get removeMemberBody =>
      'Znika z listy u wszystkich. Jeśli znów otworzy aplikację, wróci.';

  @override
  String get removeAction => 'Usuń';

  @override
  String get viewInvite => 'Pokaż zaproszenie';

  @override
  String get leaveGroup => 'Opuść grupę';

  @override
  String get me => 'ja';

  @override
  String get addMembers => 'Dodaj członków';

  @override
  String get back => 'Wstecz';

  @override
  String get members => 'Członkowie';

  @override
  String get viewRadar => 'Widok radaru';

  @override
  String get viewCompass => 'Widok kompasu';

  @override
  String get stopGuidance => 'Wyłącz nawigację';

  @override
  String get refresh => 'Odśwież';

  @override
  String get follow5min => 'Śledź 5 min';

  @override
  String stopWithTime(String time) {
    return 'Stop $time';
  }

  @override
  String get aloneInGroup => 'W tej grupie jesteś tylko ty.';

  @override
  String get inviteFriends => 'Zaproś znajomych';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znajomi · $count widocznych',
      many: 'Znajomi · $count widocznych',
      few: 'Znajomi · $count widocznych',
      one: 'Znajomi · $count widoczny',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'czekam…';

  @override
  String get searching => 'Szukam…';

  @override
  String get nobodyToFind => 'Nie ma kogo szukać';

  @override
  String get justNow => 'teraz';

  @override
  String secondsAgo(int n) {
    return '$n s temu';
  }

  @override
  String minutesAgo(int n) {
    return '$n min temu';
  }

  @override
  String hoursAgo(int n) {
    return '$n h temu';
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
  String get compassUnavailable => 'Kompas niedostępny — północ u góry';

  @override
  String get compassUnreliable =>
      'Kompas niedokładny — skalibruj go (ruch po ósemce)';

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'E';

  @override
  String get compassS => 'S';

  @override
  String get compassW => 'W';

  @override
  String get relayConnected => 'Połączono';

  @override
  String get relayConnecting => 'Łączenie…';

  @override
  String get relayOffline => 'Offline';

  @override
  String get relayNotConfigured => 'Brak przekaźnika';

  @override
  String get relayAlertNone =>
      'Brak przekaźnika. Zeskanuj zaproszenie lub wpisz jego adres.';

  @override
  String get relayAlertOffline =>
      'Przekaźnik niedostępny. Ponawiam automatycznie.';

  @override
  String get stayFindable => 'Daj się znaleźć';

  @override
  String get stayFindableOff => 'Nawet przy wyłączonym ekranie';

  @override
  String get stayFindableOn => 'Znajomi cię znajdą, ekran wyłączony';

  @override
  String get stayFindableNeedPerms =>
      'Zezwól na lokalizację i powiadomienia, aby dać się znaleźć.';

  @override
  String get allReady => 'Gotowe';

  @override
  String get gpsOff => 'GPS wyłączony';

  @override
  String get turnOn => 'Włącz';

  @override
  String get locationDenied => 'Lokalizacja: brak zgody';

  @override
  String get allow => 'Zezwól';

  @override
  String get locationAlways => 'Lokalizacja: wybierz „Zawsze”';

  @override
  String get adjust => 'Ustaw';

  @override
  String get notificationsBlocked => 'Powiadomienia zablokowane';

  @override
  String get batteryRestricted => 'Bateria: Android może zamknąć aplikację';

  @override
  String get fix => 'Napraw';

  @override
  String get notifText => 'Znajomi mogą cię znaleźć';

  @override
  String get notifChannelDesc => 'Dzięki temu znajomi mogą cię znaleźć.';

  @override
  String get settingsProfile => 'Profil';

  @override
  String get myName => 'Moje imię';

  @override
  String get nameSaved => 'Imię zapisane';

  @override
  String get relaySaved => 'Przekaźnik zapisany';

  @override
  String get positionSaved => 'Pozycja zapisana';

  @override
  String get settingsConnection => 'Połączenie';

  @override
  String get relayAddress => 'Adres przekaźnika';

  @override
  String get save => 'Zapisz';

  @override
  String get relayHint =>
      'Nic nie trzeba ustawiać: w razie potrzeby zmieni go zaproszenie.';

  @override
  String get bluetoothTitle => 'Bluetooth między telefonami';

  @override
  String get bluetoothSubtitle => 'Eksperymentalne, bez sieci';

  @override
  String get settingsPositionDesktop => 'Moja pozycja (komputer)';

  @override
  String get latitude => 'Szerokość';

  @override
  String get longitude => 'Długość';

  @override
  String get settingsHelp => 'Pomoc';

  @override
  String get replayTutorial => 'Powtórz samouczek';

  @override
  String updateAvailable(String version) {
    return 'Dostępna wersja $version';
  }

  @override
  String get install => 'Zainstaluj';

  @override
  String get later => 'Później';

  @override
  String appVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String get checkUpdate => 'Sprawdź';

  @override
  String get upToDate => 'Masz najnowszą wersję';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String autoStopAt(String time) {
    return 'Koniec o $time';
  }

  @override
  String get noTimeLimit => 'Bez limitu';

  @override
  String get change => 'Zmień';

  @override
  String get stayFindableFor => 'Daj się znaleźć przez';

  @override
  String hoursShort(int n) {
    return '$n godz.';
  }

  @override
  String get otherDuration => 'Inny…';

  @override
  String get durationHours => 'Liczba godzin';

  @override
  String get meetingPoint => 'Miejsce spotkania';

  @override
  String get meetingPointExplain =>
      'Zostaw znacznik tam, gdzie jesteś. Kompas znajomych może na niego wskazywać.';

  @override
  String get meetingPointName => 'Nazwa (opcjonalnie)';

  @override
  String get meetingPointHint => 'Namiot, auto…';

  @override
  String get meetingPointSetHere => 'Ustaw tutaj';

  @override
  String get meetingPointRemove => 'Usuń';

  @override
  String meetingPointBy(String name) {
    return 'od: $name';
  }

  @override
  String get positionUnavailable => 'Pozycja niedostępna';

  @override
  String get rally => 'Zwołaj wszystkich';

  @override
  String get rallySent => 'Wezwanie wysłane';

  @override
  String get rallyNotSent => 'Offline: nie wysłano';

  @override
  String rallyNotifTitle(String name) {
    return '$name zwołuje wszystkich';
  }

  @override
  String get rallyChannel => 'Zbiórka';

  @override
  String get rallyMine => 'Zwołujesz wszystkich';

  @override
  String get rallyYes => 'Idę';

  @override
  String get rallyNo => 'Nie przyjdę';

  @override
  String rallyComing(String name) {
    return '$name idzie';
  }

  @override
  String rallyNotComing(String name) {
    return '$name nie przyjdzie';
  }

  @override
  String get veryClose => 'tuż obok';

  @override
  String get skip => 'Pomiń';

  @override
  String get next => 'Dalej';

  @override
  String get letsGo => 'Zaczynamy';

  @override
  String get tuto1Title => 'Idź za strzałką';

  @override
  String get tuto1Body =>
      'Dotknij grupy: kompas wskaże najbliższego znajomego i odległość do niego. Dotknij innego imienia, aby zmienić znajomego.';

  @override
  String get tuto2Title => 'Zaproś znajomych';

  @override
  String get tuto2Body =>
      'Utwórz grupę i pokaż jej kod QR. Znajomi go skanują i już są w grupie, bez żadnych ustawień.';

  @override
  String get tuto3Title => 'Daj się znaleźć';

  @override
  String get tuto3Body =>
      'Włącz „Daj się znaleźć”: znajomi znajdą cię nawet przy wyłączonym ekranie, tak długo, jak chcesz. Jeśli przeszkadza ustawienie telefonu, aplikacja powie które.';

  @override
  String get tuto4Title => 'Tylko między wami';

  @override
  String get tuto4Body =>
      'Twoja pozycja jest szyfrowana: odczytają ją tylko członkowie grupy. Jest wysyłana dopiero wtedy, gdy poprosi o nią znajomy.';

  @override
  String get tuto5Title => 'Umówcie miejsce spotkania';

  @override
  String get tuto5Body =>
      'Dotknij flagi, aby ustawić miejsce spotkania tam, gdzie jesteś. Dzwonek zwołuje wszystkich: znajomi dostają powiadomienie i piszą, czy przyjdą.';
}
