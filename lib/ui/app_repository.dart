import 'package:flutter/foundation.dart';
import 'models.dart';
import '../app/geo.dart';
import '../app/location_service.dart' show LocatedPosition;

export 'models.dart';
export '../app/geo.dart' show GeoPoint;
export '../app/location_service.dart' show LocatedPosition;

/// Source de données de l'app, observable. Implémentation fake (tests/dev) et
/// réelle (crypto/mesh/stockage), sans toucher les écrans.
abstract class AppRepository extends ChangeNotifier {
  AppIdentity? get identity;
  Future<void> createIdentity(String name);

  /// Change mon prénom affiché (et le republie aux groupes).
  Future<void> renameIdentity(String name);

  List<GroupSummary> get groups;
  List<GroupMember> members(String groupId);
  Future<GroupSummary> createGroup(String name);
  String inviteFor(String groupId);

  /// Rejoint le groupe de l'invitation. Si je n'ai pas encore de relais,
  /// j'adopte celui de l'invitation. Si j'en ai déjà un différent, je ne le
  /// change que si [adoptRelay] est vrai.
  Future<void> joinFromInvite(String payload, {bool adoptRelay = false});

  /// Quitte un groupe (le retire localement et prévient les autres).
  Future<void> leaveGroup(String groupId);

  /// Retire un AUTRE membre de la liste, chez tout le groupe (membre fantôme :
  /// app désinstallée, téléphone changé). Ce n'est pas une exclusion : s'il
  /// rouvre l'app, il revient. Renvoie false si rien n'a changé (hors ligne,
  /// membre inconnu, moi-même).
  Future<bool> removeMember(String groupId, String memberId);

  AppSettings get settings;
  void updateSettings(AppSettings settings);

  /// État du lien avec le relais.
  RelayStatus get relayStatus;

  GeoPoint get myPosition;

  /// Ma position courante pour servir de centre au radar : vrai GPS sur mobile,
  /// coordonnées manuelles sur desktop. Repli sur [myPosition] si le GPS n'a pas
  /// (encore) de fix.
  Future<GeoPoint> currentPosition();

  /// Flux de ma position : émet à chaque déplacement (mobile). Permet au radar
  /// de garder mon centre à jour tant que l'écran Localiser est ouvert — donc de
  /// voir la distance diminuer en marchant, même sur une demande momentanée.
  /// Flux vide sur desktop/test (position manuelle, pas de mouvement).
  Stream<GeoPoint> positionUpdates();

  /// Ouvre (ou rétablit) le lien avec le relais. Ne lève jamais : hors-ligne,
  /// l'état se lit dans [relayStatus].
  Future<void> ensureConnected();

  /// Coupe le lien avec le relais quand l'app passe en arrière-plan (le mode
  /// festival, lui, garde le sien). [ensureConnected] le rétablit.
  Future<void> suspend();

  /// Publie ma fiche et récupère la liste des membres de mes groupes depuis
  /// l'annuaire du relais. Échoue silencieusement hors-ligne.
  Future<void> refreshGroups();

  Future<void> requestLocation({
    required String groupId,
    required String targetId,
    bool live = false,
  });

  LocatedPosition? located(String responderId);

  /// Rendez-vous du groupe (`null` = aucun).
  MeetingSpot? meetingPoint(String groupId);

  /// Pose le rendez-vous du groupe LÀ OÙ JE SUIS (remplace l'ancien) et le
  /// partage, chiffré, avec le groupe. False si ma position est inconnue.
  Future<bool> setMeetingPoint(String groupId, {String label = ''});

  /// Retire le rendez-vous du groupe, pour tout le monde.
  Future<void> clearMeetingPoint(String groupId);

  /// Sonne le ralliement : appelle les autres membres au rendez-vous (ils
  /// reçoivent une notification). False si rien n'est parti : pas de
  /// rendez-vous, ou relais injoignable.
  Future<bool> ringRally(String groupId);

  /// Ralliement en cours dans le groupe (`null` = aucun, ou trop ancien).
  RallyStatus? rally(String groupId);

  /// Répond au ralliement en cours : [coming] vrai = « j'arrive ». Tout le
  /// groupe voit la réponse ; on peut en changer. False si rien n'est parti.
  Future<bool> answerRally(String groupId, bool coming);
}
