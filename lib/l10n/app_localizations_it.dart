// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTagline => 'Ritrova i tuoi amici tra la folla.';

  @override
  String get privacyLine => 'Posizioni cifrate: le vedono solo i tuoi amici.';

  @override
  String get yourName => 'Il tuo nome';

  @override
  String get start => 'Inizia';

  @override
  String get myGroups => 'I miei gruppi';

  @override
  String get settings => 'Impostazioni';

  @override
  String get noGroupYet => 'Nessun gruppo';

  @override
  String get noGroupHint => 'Creane uno o entra in quello di un amico.';

  @override
  String get create => 'Crea';

  @override
  String get join => 'Entra';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membri',
      one: '$count membro',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Per ora solo tu';

  @override
  String get newGroup => 'Nuovo gruppo';

  @override
  String get groupName => 'Nome gruppo';

  @override
  String get inviteAfterHint => 'Inviterai i tuoi amici subito dopo.';

  @override
  String get joinGroupTitle => 'Entra in un gruppo';

  @override
  String get scanQr => 'Scansiona codice QR';

  @override
  String get scanQrUnavailable => 'Scansiona QR (fotocamera assente)';

  @override
  String get orPasteLink => 'oppure incolla il link ricevuto';

  @override
  String get invalidInvite => 'Invito non valido';

  @override
  String get groupJoined => 'Sei nel gruppo';

  @override
  String get scanTitle => 'Scansiona il QR';

  @override
  String get cameraDenied => 'Fotocamera negata';

  @override
  String get cameraUnavailable => 'Fotocamera non disponibile';

  @override
  String get retry => 'Riprova';

  @override
  String get joinConfirmTitle => 'Entrare nel gruppo?';

  @override
  String invitedBy(String name) {
    return 'Invito di $name';
  }

  @override
  String get otherRelayWarning =>
      'Questo gruppo usa un altro relay. Se entri, il tuo relay cambia: i tuoi gruppi attuali non saranno più raggiungibili.';

  @override
  String get cancel => 'Annulla';

  @override
  String inviteTitle(String group) {
    return 'Invita in $group';
  }

  @override
  String get inviteScanHint => 'Fai scansionare il QR al tuo amico';

  @override
  String get shareLink => 'Condividi link';

  @override
  String get copyLink => 'Copia link';

  @override
  String get linkCopied => 'Link copiato';

  @override
  String get inviteWarning =>
      'Chiunque abbia questo link può entrare nel gruppo: dallo solo ai tuoi amici.';

  @override
  String get groupFallback => 'Gruppo';

  @override
  String get leaveGroupQuestion => 'Uscire dal gruppo?';

  @override
  String get leaveGroupBody =>
      'I tuoi amici non potranno più localizzarti qui.';

  @override
  String get leave => 'Esci';

  @override
  String get removeMember => 'Rimuovi dal gruppo';

  @override
  String removeMemberQuestion(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get removeMemberBody =>
      'Sparisce dalla lista di tutti. Se riapre l\'app, ritorna.';

  @override
  String get removeAction => 'Rimuovi';

  @override
  String get viewInvite => 'Mostra l\'invito';

  @override
  String get leaveGroup => 'Esci dal gruppo';

  @override
  String get me => 'io';

  @override
  String get addMembers => 'Aggiungi membri';

  @override
  String get back => 'Indietro';

  @override
  String get members => 'Membri';

  @override
  String get viewRadar => 'Vista radar';

  @override
  String get viewCompass => 'Vista bussola';

  @override
  String get stopGuidance => 'Ferma la guida';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get follow5min => 'Segui 5 min';

  @override
  String stopWithTime(String time) {
    return 'Ferma $time';
  }

  @override
  String get aloneInGroup => 'Sei da solo in questo gruppo.';

  @override
  String get inviteFriends => 'Invita amici';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amici · $count visibili',
      one: 'Amici · $count visibile',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'in attesa…';

  @override
  String get searching => 'Ricerca…';

  @override
  String get nobodyToFind => 'Nessuno da trovare';

  @override
  String get justNow => 'adesso';

  @override
  String secondsAgo(int n) {
    return '$n s fa';
  }

  @override
  String minutesAgo(int n) {
    return '$n min fa';
  }

  @override
  String hoursAgo(int n) {
    return '$n h fa';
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
  String get compassUnavailable => 'Bussola non disponibile — nord in alto';

  @override
  String get compassUnreliable =>
      'Bussola poco affidabile — calibrala (movimento a 8)';

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'E';

  @override
  String get compassS => 'S';

  @override
  String get compassW => 'O';

  @override
  String get relayConnected => 'Connesso';

  @override
  String get relayConnecting => 'Connessione…';

  @override
  String get relayOffline => 'Offline';

  @override
  String get relayNotConfigured => 'Relay non configurato';

  @override
  String get relayAlertNone =>
      'Nessun relay. Scansiona un invito o inserisci il suo indirizzo.';

  @override
  String get relayAlertOffline =>
      'Relay non raggiungibile. Nuovo tentativo automatico.';

  @override
  String get stayFindable => 'Fatti trovare';

  @override
  String get stayFindableOff => 'Anche a schermo spento';

  @override
  String get stayFindableOn => 'Gli amici ti trovano, a schermo spento';

  @override
  String get stayFindableNeedPerms =>
      'Consenti posizione e notifiche per farti trovare.';

  @override
  String get allReady => 'Tutto pronto';

  @override
  String get gpsOff => 'GPS spento';

  @override
  String get turnOn => 'Accendi';

  @override
  String get locationDenied => 'Posizione negata';

  @override
  String get allow => 'Consenti';

  @override
  String get locationAlways => 'Posizione: scegli «Sempre»';

  @override
  String get adjust => 'Regola';

  @override
  String get notificationsBlocked => 'Notifiche bloccate';

  @override
  String get batteryRestricted => 'Batteria: Android può chiudere l\'app';

  @override
  String get fix => 'Correggi';

  @override
  String get notifText => 'I tuoi amici possono trovarti';

  @override
  String get notifChannelDesc => 'Ti fa trovare dai tuoi amici.';

  @override
  String get settingsProfile => 'Profilo';

  @override
  String get myName => 'Il mio nome';

  @override
  String get nameSaved => 'Nome salvato';

  @override
  String get relaySaved => 'Relay salvato';

  @override
  String get positionSaved => 'Posizione salvata';

  @override
  String get settingsConnection => 'Connessione';

  @override
  String get relayAddress => 'Indirizzo relay';

  @override
  String get save => 'Salva';

  @override
  String get relayHint =>
      'Niente da configurare: un invito lo cambia se serve.';

  @override
  String get bluetoothTitle => 'Bluetooth tra telefoni';

  @override
  String get bluetoothSubtitle => 'Sperimentale, senza rete';

  @override
  String get settingsPositionDesktop => 'La mia posizione (computer)';

  @override
  String get latitude => 'Latitudine';

  @override
  String get longitude => 'Longitudine';

  @override
  String get settingsHelp => 'Aiuto';

  @override
  String get replayTutorial => 'Rivedi il tutorial';

  @override
  String updateAvailable(String version) {
    return 'Versione $version disponibile';
  }

  @override
  String get install => 'Installa';

  @override
  String get later => 'Più tardi';

  @override
  String appVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get checkUpdate => 'Controlla';

  @override
  String get upToDate => 'Hai l\'ultima versione';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String autoStopAt(String time) {
    return 'Si ferma: $time';
  }

  @override
  String get noTimeLimit => 'Senza limite';

  @override
  String get change => 'Cambia';

  @override
  String get stayFindableFor => 'Fatti trovare per';

  @override
  String hoursShort(int n) {
    return '$n h';
  }

  @override
  String get otherDuration => 'Altro…';

  @override
  String get durationHours => 'Numero di ore';

  @override
  String get meetingPoint => 'Punto d\'incontro';

  @override
  String get meetingPointExplain =>
      'Metti un segnaposto dove sei. La bussola dei tuoi amici può puntarlo.';

  @override
  String get meetingPointName => 'Nome (facoltativo)';

  @override
  String get meetingPointHint => 'Tenda, auto…';

  @override
  String get meetingPointSetHere => 'Metti qui';

  @override
  String get meetingPointRemove => 'Elimina';

  @override
  String meetingPointBy(String name) {
    return 'messo da $name';
  }

  @override
  String get positionUnavailable => 'Posizione non disponibile';

  @override
  String get rally => 'Chiama a raccolta';

  @override
  String get rallySent => 'Chiamata inviata';

  @override
  String get rallyNotSent => 'Offline: non inviato';

  @override
  String rallyNotifTitle(String name) {
    return '$name chiama a raccolta';
  }

  @override
  String get rallyChannel => 'Chiamata a raccolta';

  @override
  String get rallyMine => 'Hai chiamato a raccolta';

  @override
  String get rallyYes => 'Arrivo';

  @override
  String get rallyNo => 'Non vengo';

  @override
  String rallyComing(String name) {
    return '$name sta arrivando';
  }

  @override
  String rallyNotComing(String name) {
    return '$name non viene';
  }

  @override
  String get veryClose => 'vicinissimo';

  @override
  String get skip => 'Salta';

  @override
  String get next => 'Avanti';

  @override
  String get letsGo => 'Si parte';

  @override
  String get tuto1Title => 'Segui la freccia';

  @override
  String get tuto1Body =>
      'Tocca un gruppo: la bussola punta verso l\'amico più vicino e ne indica la distanza. Tocca un altro nome per cambiare amico.';

  @override
  String get tuto2Title => 'Invita i tuoi amici';

  @override
  String get tuto2Body =>
      'Crea un gruppo e mostra il suo codice QR. I tuoi amici lo scansionano e sono nel gruppo, senza configurare nulla.';

  @override
  String get tuto3Title => 'Fatti trovare';

  @override
  String get tuto3Body =>
      'Attiva «Fatti trovare»: gli amici ti trovano anche a schermo spento, per il tempo che scegli. Se un\'impostazione del telefono lo impedisce, l\'app ti dice quale.';

  @override
  String get tuto4Title => 'Solo tra di voi';

  @override
  String get tuto4Body =>
      'La tua posizione è cifrata: la leggono solo i membri del gruppo. Viene inviata solo quando un amico la richiede.';

  @override
  String get tuto5Title => 'Datevi un punto d\'incontro';

  @override
  String get tuto5Body =>
      'Tocca la bandierina per mettere un punto d\'incontro dove sei. La campanella chiama tutti: gli amici ricevono un avviso e dicono se vengono.';
}
