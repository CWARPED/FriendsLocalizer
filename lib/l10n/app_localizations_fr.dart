// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTagline => 'Retrouve tes amis dans la foule.';

  @override
  String get privacyLine => 'Positions chiffrées : seuls tes amis les voient.';

  @override
  String get yourName => 'Ton prénom';

  @override
  String get start => 'Commencer';

  @override
  String get myGroups => 'Mes groupes';

  @override
  String get settings => 'Réglages';

  @override
  String get noGroupYet => 'Aucun groupe pour l\'instant';

  @override
  String get noGroupHint => 'Crée le tien ou rejoins celui d\'un ami.';

  @override
  String get create => 'Créer';

  @override
  String get join => 'Rejoindre';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '1 membre',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Toi seul pour l\'instant';

  @override
  String get newGroup => 'Nouveau groupe';

  @override
  String get groupName => 'Nom du groupe';

  @override
  String get inviteAfterHint => 'Tu inviteras tes amis juste après.';

  @override
  String get joinGroupTitle => 'Rejoindre un groupe';

  @override
  String get scanQr => 'Scanner un QR code';

  @override
  String get scanQrUnavailable => 'Scanner un QR (caméra indisponible ici)';

  @override
  String get orPasteLink => 'ou colle le lien reçu';

  @override
  String get invalidInvite => 'Invitation invalide';

  @override
  String get groupJoined => 'Groupe rejoint';

  @override
  String get scanTitle => 'Scanner le QR';

  @override
  String get cameraDenied => 'Caméra refusée';

  @override
  String get cameraUnavailable => 'Caméra indisponible';

  @override
  String get retry => 'Réessayer';

  @override
  String get joinConfirmTitle => 'Rejoindre le groupe ?';

  @override
  String invitedBy(String name) {
    return 'Invité par $name';
  }

  @override
  String get otherRelayWarning =>
      'Ce groupe utilise un autre relais. Le rejoindre change ton relais : tes groupes actuels ne seront plus joignables.';

  @override
  String get cancel => 'Annuler';

  @override
  String inviteTitle(String group) {
    return 'Inviter dans $group';
  }

  @override
  String get inviteScanHint => 'Fais scanner ce QR par ton ami';

  @override
  String get shareLink => 'Partager le lien';

  @override
  String get copyLink => 'Copier le lien';

  @override
  String get linkCopied => 'Lien copié';

  @override
  String get inviteWarning =>
      'Ce lien ouvre le groupe à qui le possède : ne le donne qu\'à tes amis.';

  @override
  String get groupFallback => 'Groupe';

  @override
  String get leaveGroupQuestion => 'Quitter le groupe ?';

  @override
  String get leaveGroupBody => 'Tes amis ne pourront plus te localiser ici.';

  @override
  String get leave => 'Quitter';

  @override
  String get removeMember => 'Retirer du groupe';

  @override
  String removeMemberQuestion(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get removeMemberBody =>
      'Il disparaît de la liste chez tout le monde. S\'il rouvre l\'app, il revient.';

  @override
  String get removeAction => 'Retirer';

  @override
  String get viewInvite => 'Voir l\'invitation';

  @override
  String get leaveGroup => 'Quitter le groupe';

  @override
  String get me => 'moi';

  @override
  String get addMembers => 'Ajouter des membres';

  @override
  String get back => 'Retour';

  @override
  String get members => 'Membres';

  @override
  String get viewRadar => 'Vue radar';

  @override
  String get viewCompass => 'Vue boussole';

  @override
  String get stopGuidance => 'Arrêter le guidage';

  @override
  String get refresh => 'Actualiser';

  @override
  String get follow5min => 'Suivre 5 min';

  @override
  String stopWithTime(String time) {
    return 'Arrêter $time';
  }

  @override
  String get aloneInGroup => 'Tu es seul dans ce groupe.';

  @override
  String get inviteFriends => 'Inviter des amis';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amis · $count affichés',
      one: 'Amis · 1 affiché',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'en attente…';

  @override
  String get searching => 'Recherche…';

  @override
  String get nobodyToFind => 'Personne à trouver';

  @override
  String get justNow => 'à l\'instant';

  @override
  String secondsAgo(int n) {
    return 'il y a $n s';
  }

  @override
  String minutesAgo(int n) {
    return 'il y a $n min';
  }

  @override
  String hoursAgo(int n) {
    return 'il y a $n h';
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
  String get compassUnavailable => 'Boussole indisponible — nord en haut';

  @override
  String get compassUnreliable =>
      'Boussole peu fiable — calibre-la (geste en 8)';

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'E';

  @override
  String get compassS => 'S';

  @override
  String get compassW => 'O';

  @override
  String get relayConnected => 'Connecté';

  @override
  String get relayConnecting => 'Connexion…';

  @override
  String get relayOffline => 'Hors ligne';

  @override
  String get relayNotConfigured => 'Relais non configuré';

  @override
  String get relayAlertNone =>
      'Aucun relais. Scanne une invitation ou saisis son adresse.';

  @override
  String get relayAlertOffline =>
      'Relais injoignable. Nouvel essai automatique.';

  @override
  String get stayFindable => 'Rester trouvable';

  @override
  String get stayFindableOff => 'Même écran éteint';

  @override
  String get stayFindableOn => 'Tes amis te trouvent, écran éteint';

  @override
  String get stayFindableNeedPerms =>
      'Autorise la localisation et les notifications pour rester trouvable.';

  @override
  String get allReady => 'Tout est prêt';

  @override
  String get gpsOff => 'GPS éteint';

  @override
  String get turnOn => 'Allumer';

  @override
  String get locationDenied => 'Localisation refusée';

  @override
  String get allow => 'Autoriser';

  @override
  String get locationAlways => 'Localisation : choisis « Toujours »';

  @override
  String get adjust => 'Régler';

  @override
  String get notificationsBlocked => 'Notifications bloquées';

  @override
  String get batteryRestricted => 'Batterie : Android peut couper l\'app';

  @override
  String get fix => 'Corriger';

  @override
  String get notifText => 'Tes amis peuvent te trouver';

  @override
  String get notifChannelDesc => 'Te garde trouvable par tes amis.';

  @override
  String get settingsProfile => 'Profil';

  @override
  String get myName => 'Mon prénom';

  @override
  String get nameSaved => 'Prénom enregistré';

  @override
  String get relaySaved => 'Relais enregistré';

  @override
  String get positionSaved => 'Position enregistrée';

  @override
  String get settingsConnection => 'Connexion';

  @override
  String get relayAddress => 'Adresse du relais';

  @override
  String get save => 'Enregistrer';

  @override
  String get relayHint => 'Rien à régler : une invitation le change si besoin.';

  @override
  String get bluetoothTitle => 'Bluetooth entre téléphones';

  @override
  String get bluetoothSubtitle => 'Expérimental, sans réseau';

  @override
  String get settingsPositionDesktop => 'Ma position (ordinateur)';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get settingsHelp => 'Aide';

  @override
  String get replayTutorial => 'Revoir le tutoriel';

  @override
  String updateAvailable(String version) {
    return 'Version $version disponible';
  }

  @override
  String get install => 'Installer';

  @override
  String get later => 'Plus tard';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get checkUpdate => 'Vérifier';

  @override
  String get upToDate => 'Tu as la dernière version';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String autoStopAt(String time) {
    return 'Arrêt à $time';
  }

  @override
  String get noTimeLimit => 'Sans limite';

  @override
  String get change => 'Changer';

  @override
  String get stayFindableFor => 'Rester trouvable pendant';

  @override
  String hoursShort(int n) {
    return '$n h';
  }

  @override
  String get otherDuration => 'Autre…';

  @override
  String get durationHours => 'Nombre d\'heures';

  @override
  String get meetingPoint => 'Rendez-vous';

  @override
  String get meetingPointExplain =>
      'Pose un repère là où tu es. La boussole de tes amis peut y pointer.';

  @override
  String get meetingPointName => 'Nom (facultatif)';

  @override
  String get meetingPointHint => 'Tente, voiture…';

  @override
  String get meetingPointSetHere => 'Poser ici';

  @override
  String get meetingPointRemove => 'Supprimer';

  @override
  String meetingPointBy(String name) {
    return 'posé par $name';
  }

  @override
  String get positionUnavailable => 'Position indisponible';

  @override
  String get rally => 'Sonner le ralliement';

  @override
  String get rallySent => 'Ralliement envoyé';

  @override
  String get rallyNotSent => 'Hors ligne : non envoyé';

  @override
  String rallyNotifTitle(String name) {
    return '$name sonne le ralliement';
  }

  @override
  String get rallyChannel => 'Ralliement';

  @override
  String get rallyMine => 'Tu as sonné le ralliement';

  @override
  String get rallyYes => 'J\'arrive';

  @override
  String get rallyNo => 'Je ne viens pas';

  @override
  String rallyComing(String name) {
    return '$name arrive';
  }

  @override
  String rallyNotComing(String name) {
    return '$name ne vient pas';
  }

  @override
  String get veryClose => 'tout près';

  @override
  String get skip => 'Passer';

  @override
  String get next => 'Suivant';

  @override
  String get letsGo => 'C\'est parti';

  @override
  String get tuto1Title => 'Suis la flèche';

  @override
  String get tuto1Body =>
      'Touche un groupe : la boussole pointe vers ton ami le plus proche, avec la distance. Touche un autre prénom pour changer d\'ami.';

  @override
  String get tuto2Title => 'Invite tes amis';

  @override
  String get tuto2Body =>
      'Crée un groupe et montre son QR code. Tes amis le scannent : ils sont dans le groupe, sans rien régler.';

  @override
  String get tuto3Title => 'Reste trouvable';

  @override
  String get tuto3Body =>
      'Active « Rester trouvable » : tes amis te trouvent même écran éteint, pour la durée que tu choisis. Si un réglage du téléphone gêne, l\'app te dit lequel.';

  @override
  String get tuto4Title => 'Entre vous seulement';

  @override
  String get tuto4Body =>
      'Ta position est chiffrée : seuls les membres du groupe la lisent. Elle n\'est envoyée que lorsqu\'un ami la demande.';

  @override
  String get tuto5Title => 'Donnez-vous rendez-vous';

  @override
  String get tuto5Body =>
      'Touche le drapeau pour poser un rendez-vous là où tu es. La cloche sonne le ralliement : tes amis sont prévenus et répondent s\'ils viennent.';
}
