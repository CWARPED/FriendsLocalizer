import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// Slogan sous le nom de l'app
  ///
  /// In fr, this message translates to:
  /// **'Retrouve tes amis dans la foule.'**
  String get appTagline;

  /// Ligne de réassurance, écran d'accueil
  ///
  /// In fr, this message translates to:
  /// **'Positions chiffrées : seuls tes amis les voient.'**
  String get privacyLine;

  /// Libellé de champ
  ///
  /// In fr, this message translates to:
  /// **'Ton prénom'**
  String get yourName;

  /// Bouton
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get start;

  /// Titre de l'écran d'accueil
  ///
  /// In fr, this message translates to:
  /// **'Mes groupes'**
  String get myGroups;

  /// Titre / bouton
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settings;

  /// État vide
  ///
  /// In fr, this message translates to:
  /// **'Aucun groupe pour l\'instant'**
  String get noGroupYet;

  /// État vide, 2e ligne
  ///
  /// In fr, this message translates to:
  /// **'Crée le tien ou rejoins celui d\'un ami.'**
  String get noGroupHint;

  /// Bouton (créer un groupe)
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get create;

  /// Bouton (rejoindre un groupe)
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get join;

  /// Nombre de membres d'un groupe
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 membre} other{{count} membres}}'**
  String memberCount(int count);

  /// Groupe dont je suis le seul membre
  ///
  /// In fr, this message translates to:
  /// **'Toi seul pour l\'instant'**
  String get onlyYou;

  /// Titre d'écran
  ///
  /// In fr, this message translates to:
  /// **'Nouveau groupe'**
  String get newGroup;

  /// Libellé de champ
  ///
  /// In fr, this message translates to:
  /// **'Nom du groupe'**
  String get groupName;

  /// Aide sous le champ
  ///
  /// In fr, this message translates to:
  /// **'Tu inviteras tes amis juste après.'**
  String get inviteAfterHint;

  /// Titre d'écran
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre un groupe'**
  String get joinGroupTitle;

  /// Gros bouton
  ///
  /// In fr, this message translates to:
  /// **'Scanner un QR code'**
  String get scanQr;

  /// Bouton désactivé sur ordinateur
  ///
  /// In fr, this message translates to:
  /// **'Scanner un QR (caméra indisponible ici)'**
  String get scanQrUnavailable;

  /// Séparateur
  ///
  /// In fr, this message translates to:
  /// **'ou colle le lien reçu'**
  String get orPasteLink;

  /// Message d'erreur
  ///
  /// In fr, this message translates to:
  /// **'Invitation invalide'**
  String get invalidInvite;

  /// Confirmation brève
  ///
  /// In fr, this message translates to:
  /// **'Groupe rejoint'**
  String get groupJoined;

  /// Titre d'écran
  ///
  /// In fr, this message translates to:
  /// **'Scanner le QR'**
  String get scanTitle;

  /// Écran de scan du QR : la permission caméra est refusée
  ///
  /// In fr, this message translates to:
  /// **'Caméra refusée'**
  String get cameraDenied;

  /// Écran de scan du QR : la caméra ne démarre pas
  ///
  /// In fr, this message translates to:
  /// **'Caméra indisponible'**
  String get cameraUnavailable;

  /// Bouton court
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// Titre de boîte de dialogue
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre le groupe ?'**
  String get joinConfirmTitle;

  /// Qui a créé l'invitation
  ///
  /// In fr, this message translates to:
  /// **'Invité par {name}'**
  String invitedBy(String name);

  /// Avertissement. « Relais » = le serveur qui transmet les messages chiffrés
  ///
  /// In fr, this message translates to:
  /// **'Ce groupe utilise un autre relais. Le rejoindre change ton relais : tes groupes actuels ne seront plus joignables.'**
  String get otherRelayWarning;

  /// Bouton
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// Titre d'écran ; group = nom du groupe
  ///
  /// In fr, this message translates to:
  /// **'Inviter dans {group}'**
  String inviteTitle(String group);

  /// Consigne au-dessus du QR code
  ///
  /// In fr, this message translates to:
  /// **'Fais scanner ce QR par ton ami'**
  String get inviteScanHint;

  /// Bouton
  ///
  /// In fr, this message translates to:
  /// **'Partager le lien'**
  String get shareLink;

  /// Bouton
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get copyLink;

  /// Confirmation brève
  ///
  /// In fr, this message translates to:
  /// **'Lien copié'**
  String get linkCopied;

  /// Avertissement de sécurité
  ///
  /// In fr, this message translates to:
  /// **'Ce lien ouvre le groupe à qui le possède : ne le donne qu\'à tes amis.'**
  String get inviteWarning;

  /// Nom affiché si le groupe n'a pas de nom
  ///
  /// In fr, this message translates to:
  /// **'Groupe'**
  String get groupFallback;

  /// Titre de boîte de dialogue
  ///
  /// In fr, this message translates to:
  /// **'Quitter le groupe ?'**
  String get leaveGroupQuestion;

  /// Corps de la boîte de dialogue
  ///
  /// In fr, this message translates to:
  /// **'Tes amis ne pourront plus te localiser ici.'**
  String get leaveGroupBody;

  /// Bouton de confirmation
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get leave;

  /// Info-bulle du bouton à côté d'un membre : l'effacer de la liste du groupe
  ///
  /// In fr, this message translates to:
  /// **'Retirer du groupe'**
  String get removeMember;

  /// Titre de confirmation ; name = prénom du membre
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name} ?'**
  String removeMemberQuestion(String name);

  /// Explication courte sous la confirmation de retrait d'un membre
  ///
  /// In fr, this message translates to:
  /// **'Il disparaît de la liste chez tout le monde. S\'il rouvre l\'app, il revient.'**
  String get removeMemberBody;

  /// Bouton de confirmation, très court
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get removeAction;

  /// Entrée de menu
  ///
  /// In fr, this message translates to:
  /// **'Voir l\'invitation'**
  String get viewInvite;

  /// Entrée de menu
  ///
  /// In fr, this message translates to:
  /// **'Quitter le groupe'**
  String get leaveGroup;

  /// Étiquette à côté de mon propre nom dans la liste
  ///
  /// In fr, this message translates to:
  /// **'moi'**
  String get me;

  /// Bouton
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des membres'**
  String get addMembers;

  /// Info-bulle
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// Info-bulle
  ///
  /// In fr, this message translates to:
  /// **'Membres'**
  String get members;

  /// Info-bulle du bouton de bascule
  ///
  /// In fr, this message translates to:
  /// **'Vue radar'**
  String get viewRadar;

  /// Info-bulle du bouton de bascule
  ///
  /// In fr, this message translates to:
  /// **'Vue boussole'**
  String get viewCompass;

  /// Info-bulle
  ///
  /// In fr, this message translates to:
  /// **'Arrêter le guidage'**
  String get stopGuidance;

  /// Bouton : redemander la position des amis
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get refresh;

  /// Bouton : suivi en direct pendant 5 minutes. Doit rester très court
  ///
  /// In fr, this message translates to:
  /// **'Suivre 5 min'**
  String get follow5min;

  /// Bouton ; time = temps restant, ex. 4:32
  ///
  /// In fr, this message translates to:
  /// **'Arrêter {time}'**
  String stopWithTime(String time);

  /// État vide
  ///
  /// In fr, this message translates to:
  /// **'Tu es seul dans ce groupe.'**
  String get aloneInGroup;

  /// Bouton
  ///
  /// In fr, this message translates to:
  /// **'Inviter des amis'**
  String get inviteFriends;

  /// En-tête de la liste d'amis
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Amis · 1 affiché} other{Amis · {count} affichés}}'**
  String friendsShown(int count);

  /// Ami dont on n'a pas encore reçu la position
  ///
  /// In fr, this message translates to:
  /// **'en attente…'**
  String get waiting;

  /// Sous la boussole tant que personne n'est localisé
  ///
  /// In fr, this message translates to:
  /// **'Recherche…'**
  String get searching;

  /// Sous la boussole quand le groupe est vide
  ///
  /// In fr, this message translates to:
  /// **'Personne à trouver'**
  String get nobodyToFind;

  /// Âge d'une position : moins de 10 secondes
  ///
  /// In fr, this message translates to:
  /// **'à l\'instant'**
  String get justNow;

  /// Âge d'une position, secondes (abréviation)
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} s'**
  String secondsAgo(int n);

  /// Âge d'une position, minutes (abréviation)
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} min'**
  String minutesAgo(int n);

  /// Âge d'une position, heures (abréviation)
  ///
  /// In fr, this message translates to:
  /// **'il y a {n} h'**
  String hoursAgo(int n);

  /// Distance en mètres
  ///
  /// In fr, this message translates to:
  /// **'{n} m'**
  String distanceMeters(String n);

  /// Distance en kilomètres
  ///
  /// In fr, this message translates to:
  /// **'{n} km'**
  String distanceKm(String n);

  /// Bandeau d'information
  ///
  /// In fr, this message translates to:
  /// **'Boussole indisponible — nord en haut'**
  String get compassUnavailable;

  /// Bandeau d'information
  ///
  /// In fr, this message translates to:
  /// **'Boussole peu fiable — calibre-la (geste en 8)'**
  String get compassUnreliable;

  /// Point cardinal Nord, 1 lettre/caractère
  ///
  /// In fr, this message translates to:
  /// **'N'**
  String get compassN;

  /// Point cardinal Est, 1 lettre/caractère
  ///
  /// In fr, this message translates to:
  /// **'E'**
  String get compassE;

  /// Point cardinal Sud, 1 lettre/caractère
  ///
  /// In fr, this message translates to:
  /// **'S'**
  String get compassS;

  /// Point cardinal Ouest, 1 lettre/caractère
  ///
  /// In fr, this message translates to:
  /// **'O'**
  String get compassW;

  /// État du lien avec le relais
  ///
  /// In fr, this message translates to:
  /// **'Connecté'**
  String get relayConnected;

  /// État du lien avec le relais
  ///
  /// In fr, this message translates to:
  /// **'Connexion…'**
  String get relayConnecting;

  /// État du lien avec le relais
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get relayOffline;

  /// État du lien avec le relais
  ///
  /// In fr, this message translates to:
  /// **'Relais non configuré'**
  String get relayNotConfigured;

  /// Alerte
  ///
  /// In fr, this message translates to:
  /// **'Aucun relais. Scanne une invitation ou saisis son adresse.'**
  String get relayAlertNone;

  /// Alerte
  ///
  /// In fr, this message translates to:
  /// **'Relais injoignable. Nouvel essai automatique.'**
  String get relayAlertOffline;

  /// NOM DE LA FONCTION : rester localisable par ses amis même écran éteint. Court, 2-3 mots
  ///
  /// In fr, this message translates to:
  /// **'Rester trouvable'**
  String get stayFindable;

  /// Sous-titre quand la fonction est désactivée
  ///
  /// In fr, this message translates to:
  /// **'Même écran éteint'**
  String get stayFindableOff;

  /// Sous-titre quand la fonction est active
  ///
  /// In fr, this message translates to:
  /// **'Tes amis te trouvent, écran éteint'**
  String get stayFindableOn;

  /// Message quand les permissions sont refusées
  ///
  /// In fr, this message translates to:
  /// **'Autorise la localisation et les notifications pour rester trouvable.'**
  String get stayFindableNeedPerms;

  /// Bilan : tous les réglages du téléphone sont bons
  ///
  /// In fr, this message translates to:
  /// **'Tout est prêt'**
  String get allReady;

  /// Problème détecté
  ///
  /// In fr, this message translates to:
  /// **'GPS éteint'**
  String get gpsOff;

  /// Bouton court
  ///
  /// In fr, this message translates to:
  /// **'Allumer'**
  String get turnOn;

  /// Problème détecté
  ///
  /// In fr, this message translates to:
  /// **'Localisation refusée'**
  String get locationDenied;

  /// Bouton court
  ///
  /// In fr, this message translates to:
  /// **'Autoriser'**
  String get allow;

  /// Problème détecté : l'utilisateur doit choisir l'option système « Toujours autoriser »
  ///
  /// In fr, this message translates to:
  /// **'Localisation : choisis « Toujours »'**
  String get locationAlways;

  /// Bouton court
  ///
  /// In fr, this message translates to:
  /// **'Régler'**
  String get adjust;

  /// Problème détecté
  ///
  /// In fr, this message translates to:
  /// **'Notifications bloquées'**
  String get notificationsBlocked;

  /// Problème détecté : optimisation de batterie active
  ///
  /// In fr, this message translates to:
  /// **'Batterie : Android peut couper l\'app'**
  String get batteryRestricted;

  /// Bouton court
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get fix;

  /// Texte de la notification permanente
  ///
  /// In fr, this message translates to:
  /// **'Tes amis peuvent te trouver'**
  String get notifText;

  /// Description du canal de notification Android
  ///
  /// In fr, this message translates to:
  /// **'Te garde trouvable par tes amis.'**
  String get notifChannelDesc;

  /// Titre de section
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get settingsProfile;

  /// Libellé de champ
  ///
  /// In fr, this message translates to:
  /// **'Mon prénom'**
  String get myName;

  /// Confirmation brève
  ///
  /// In fr, this message translates to:
  /// **'Prénom enregistré'**
  String get nameSaved;

  /// Confirmation brève
  ///
  /// In fr, this message translates to:
  /// **'Relais enregistré'**
  String get relaySaved;

  /// Confirmation brève
  ///
  /// In fr, this message translates to:
  /// **'Position enregistrée'**
  String get positionSaved;

  /// Titre de section
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get settingsConnection;

  /// Libellé de champ
  ///
  /// In fr, this message translates to:
  /// **'Adresse du relais'**
  String get relayAddress;

  /// Info-bulle
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// Aide sous le champ
  ///
  /// In fr, this message translates to:
  /// **'Rien à régler : une invitation le change si besoin.'**
  String get relayHint;

  /// Interrupteur
  ///
  /// In fr, this message translates to:
  /// **'Bluetooth entre téléphones'**
  String get bluetoothTitle;

  /// Sous-titre de l'interrupteur
  ///
  /// In fr, this message translates to:
  /// **'Expérimental, sans réseau'**
  String get bluetoothSubtitle;

  /// Titre de section, version ordinateur
  ///
  /// In fr, this message translates to:
  /// **'Ma position (ordinateur)'**
  String get settingsPositionDesktop;

  /// Libellé de champ
  ///
  /// In fr, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// Libellé de champ
  ///
  /// In fr, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// Titre de section
  ///
  /// In fr, this message translates to:
  /// **'Aide'**
  String get settingsHelp;

  /// Entrée de menu
  ///
  /// In fr, this message translates to:
  /// **'Revoir le tutoriel'**
  String get replayTutorial;

  /// Bandeau de l'accueil : une mise à jour de l'app existe ; version = numéro, ex. 0.3.0
  ///
  /// In fr, this message translates to:
  /// **'Version {version} disponible'**
  String updateAvailable(String version);

  /// Bouton court : installer la mise à jour
  ///
  /// In fr, this message translates to:
  /// **'Installer'**
  String get install;

  /// Info-bulle de la croix : écarter cette mise à jour
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get later;

  /// Réglages : version installée ; ex. Version 0.2.1 (9)
  ///
  /// In fr, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// Bouton court, à côté de la version installée : chercher une mise à jour maintenant
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get checkUpdate;

  /// Message bref : aucune mise à jour
  ///
  /// In fr, this message translates to:
  /// **'Tu as la dernière version'**
  String get upToDate;

  /// Titre de section
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// Choix de thème : suit le système. Très court
  ///
  /// In fr, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// Choix de thème. Très court
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// Choix de thème. Très court
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// « Rester trouvable » s'arrêtera tout seul à cette heure ; time = heure, ex. 03:15
  ///
  /// In fr, this message translates to:
  /// **'Arrêt à {time}'**
  String autoStopAt(String time);

  /// Choix de durée : pas d'arrêt automatique. Court
  ///
  /// In fr, this message translates to:
  /// **'Sans limite'**
  String get noTimeLimit;

  /// Bouton court
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get change;

  /// Titre de la liste des durées (1 h, 4 h, 12 h, Sans limite)
  ///
  /// In fr, this message translates to:
  /// **'Rester trouvable pendant'**
  String get stayFindableFor;

  /// Durée en heures, abréviation ; ex. 4 h
  ///
  /// In fr, this message translates to:
  /// **'{n} h'**
  String hoursShort(int n);

  /// Choix de durée : saisir soi-même un nombre d'heures. Court
  ///
  /// In fr, this message translates to:
  /// **'Autre…'**
  String get otherDuration;

  /// Libellé du champ de saisie d'une durée libre, en heures
  ///
  /// In fr, this message translates to:
  /// **'Nombre d\'heures'**
  String get durationHours;

  /// NOM DE LA FONCTION : un repère posé pour le groupe, vers lequel la boussole peut pointer. 1-2 mots
  ///
  /// In fr, this message translates to:
  /// **'Rendez-vous'**
  String get meetingPoint;

  /// Explication dans la feuille du rendez-vous, 1-2 lignes
  ///
  /// In fr, this message translates to:
  /// **'Pose un repère là où tu es. La boussole de tes amis peut y pointer.'**
  String get meetingPointExplain;

  /// Libellé de champ : nom du rendez-vous
  ///
  /// In fr, this message translates to:
  /// **'Nom (facultatif)'**
  String get meetingPointName;

  /// Exemples de noms de rendez-vous, dans le champ vide
  ///
  /// In fr, this message translates to:
  /// **'Tente, voiture…'**
  String get meetingPointHint;

  /// Bouton : poser le rendez-vous à ma position actuelle. Court
  ///
  /// In fr, this message translates to:
  /// **'Poser ici'**
  String get meetingPointSetHere;

  /// Bouton : supprimer le rendez-vous. Court
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get meetingPointRemove;

  /// Qui a posé le rendez-vous ; minuscule, s'affiche après une distance
  ///
  /// In fr, this message translates to:
  /// **'posé par {name}'**
  String meetingPointBy(String name);

  /// Message bref : le GPS n'a pas encore de position
  ///
  /// In fr, this message translates to:
  /// **'Position indisponible'**
  String get positionUnavailable;

  /// Bouton / info-bulle (cloche) : appeler tout le groupe au rendez-vous ; les autres reçoivent une notification. 24 caractères max
  ///
  /// In fr, this message translates to:
  /// **'Sonner le ralliement'**
  String get rally;

  /// Confirmation brève
  ///
  /// In fr, this message translates to:
  /// **'Ralliement envoyé'**
  String get rallySent;

  /// Message bref : pas de réseau, le ralliement ou la réponse n'est pas parti
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : non envoyé'**
  String get rallyNotSent;

  /// Titre de la notification reçue ; name = prénom de l'ami
  ///
  /// In fr, this message translates to:
  /// **'{name} sonne le ralliement'**
  String rallyNotifTitle(String name);

  /// Nom du canal de notification Android. 1-2 mots
  ///
  /// In fr, this message translates to:
  /// **'Ralliement'**
  String get rallyChannel;

  /// Bandeau : c'est moi qui ai appelé le groupe au rendez-vous
  ///
  /// In fr, this message translates to:
  /// **'Tu as sonné le ralliement'**
  String get rallyMine;

  /// Bouton de réponse au ralliement : je viens. Très court
  ///
  /// In fr, this message translates to:
  /// **'J\'arrive'**
  String get rallyYes;

  /// Bouton de réponse au ralliement : je ne viens pas. Court
  ///
  /// In fr, this message translates to:
  /// **'Je ne viens pas'**
  String get rallyNo;

  /// Notification reçue par celui qui a sonné le ralliement ; name = prénom
  ///
  /// In fr, this message translates to:
  /// **'{name} arrive'**
  String rallyComing(String name);

  /// Notification reçue par celui qui a sonné le ralliement ; name = prénom
  ///
  /// In fr, this message translates to:
  /// **'{name} ne vient pas'**
  String rallyNotComing(String name);

  /// Remplace l'âge de la position quand la cible est à moins de 20 m ; minuscule, s'affiche après un prénom : « Tom · tout près »
  ///
  /// In fr, this message translates to:
  /// **'tout près'**
  String get veryClose;

  /// Bouton du tutoriel
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get skip;

  /// Bouton du tutoriel
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get next;

  /// Dernier bouton du tutoriel
  ///
  /// In fr, this message translates to:
  /// **'C\'est parti'**
  String get letsGo;

  /// Tutoriel 1, titre (28 caractères max)
  ///
  /// In fr, this message translates to:
  /// **'Suis la flèche'**
  String get tuto1Title;

  /// Tutoriel 1, texte (170 caractères max)
  ///
  /// In fr, this message translates to:
  /// **'Touche un groupe : la boussole pointe vers ton ami le plus proche, avec la distance. Touche un autre prénom pour changer d\'ami.'**
  String get tuto1Body;

  /// Tutoriel 2, titre (28 caractères max)
  ///
  /// In fr, this message translates to:
  /// **'Invite tes amis'**
  String get tuto2Title;

  /// Tutoriel 2, texte (170 caractères max)
  ///
  /// In fr, this message translates to:
  /// **'Crée un groupe et montre son QR code. Tes amis le scannent : ils sont dans le groupe, sans rien régler.'**
  String get tuto2Body;

  /// Tutoriel 3, titre (28 caractères max)
  ///
  /// In fr, this message translates to:
  /// **'Reste trouvable'**
  String get tuto3Title;

  /// Tutoriel 3, texte (170 caractères max). Le nom entre guillemets doit être IDENTIQUE à la clé stayFindable
  ///
  /// In fr, this message translates to:
  /// **'Active « Rester trouvable » : tes amis te trouvent même écran éteint, pour la durée que tu choisis. Si un réglage du téléphone gêne, l\'app te dit lequel.'**
  String get tuto3Body;

  /// Tutoriel 4, titre (28 caractères max)
  ///
  /// In fr, this message translates to:
  /// **'Entre vous seulement'**
  String get tuto4Title;

  /// Tutoriel 4, texte (170 caractères max)
  ///
  /// In fr, this message translates to:
  /// **'Ta position est chiffrée : seuls les membres du groupe la lisent. Elle n\'est envoyée que lorsqu\'un ami la demande.'**
  String get tuto4Body;

  /// Tutoriel, page du rendez-vous : titre (28 caractères max)
  ///
  /// In fr, this message translates to:
  /// **'Donnez-vous rendez-vous'**
  String get tuto5Title;

  /// Tutoriel, page du rendez-vous : texte (170 caractères max). Le drapeau est le bouton en haut de la boussole
  ///
  /// In fr, this message translates to:
  /// **'Touche le drapeau pour poser un rendez-vous là où tu es. La cloche sonne le ralliement : tes amis sont prévenus et répondent s\'ils viennent.'**
  String get tuto5Body;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'nl',
    'pl',
    'pt',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
