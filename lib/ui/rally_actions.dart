import 'real_repository.dart';
import 'store.dart';

/// Répond au ralliement depuis un bouton de la notification, app fermée :
/// ouvre un dépôt de passage (lecture seule : il ne touche ni à l'identité ni
/// aux groupes), se connecte au relais, envoie la réponse, referme.
///
/// Renvoie false si rien n'est parti (plus de ralliement en cours, relais
/// injoignable) : l'appelant doit alors le dire à l'utilisateur.
Future<bool> answerRallyFromNotification(
  Store store,
  String groupId,
  bool coming, {
  String defaultRelayUrl = '',
}) async {
  final repo = await RealRepository.load(store,
      readOnly: true, defaultRelayUrl: defaultRelayUrl);
  try {
    final ok = await repo.answerRally(groupId, coming);
    // Laisse le temps au message de quitter le téléphone avant de couper.
    if (ok) await Future<void>.delayed(const Duration(milliseconds: 500));
    return ok;
  } finally {
    await repo.dispose();
  }
}
