import 'dart:convert';

/// Où l'app regarde si une version plus récente existe : un petit fichier
/// publié avec l'APK sur la page du projet (`tool/publish-pages.sh`).
const String kUpdateInfoUrl =
    'https://cwarped.github.io/FriendsLocalizer/version.json';

/// Seule origine acceptée pour l'APK proposé.
const String _apkPrefix = 'https://cwarped.github.io/FriendsLocalizer/';

/// Une version plus récente que celle installée.
class UpdateInfo {
  final int build;

  /// Numéro lisible (« 0.3.0 »).
  final String name;

  /// Adresse de l'APK.
  final String url;
  const UpdateInfo(
      {required this.build, required this.name, required this.url});
}

/// Lit le fichier de version publié. Renvoie la mise à jour s'il y en a une
/// plus récente que [currentBuild] ; `null` sinon, ou si le fichier est
/// illisible, ou si l'APK ne vient pas de la page du projet.
UpdateInfo? parseUpdate(String body, {required int currentBuild}) {
  try {
    final m = json.decode(body);
    if (m is! Map) return null;
    final build = m['build'];
    final name = m['name'];
    final url = m['url'];
    if (build is! int || name is! String || url is! String) return null;
    if (build <= currentBuild || name.isEmpty || name.length > 20) return null;
    if (!url.startsWith(_apkPrefix)) return null;
    return UpdateInfo(build: build, name: name, url: url);
  } catch (_) {
    return null;
  }
}

/// Vrai s'il est temps de reposer la question au serveur : une fois par heure
/// au plus. La demande ne part qu'à l'ouverture de l'accueil et pèse une
/// centaine d'octets : sans effet mesurable sur la batterie.
bool updateCheckDue({required int? lastCheckMs, required int nowMs}) =>
    lastCheckMs == null ||
    nowMs < lastCheckMs ||
    nowMs - lastCheckMs >= 3600 * 1000;
