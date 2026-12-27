import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app/log.dart';
import '../app/update.dart';
import '../app/version.dart';

/// D'où vient l'information « une mise à jour existe ». Abstrait pour tester
/// et capturer le bandeau sans réseau.
abstract class UpdateSource {
  /// Mise à jour à proposer, ou `null` (à jour, déjà écartée, hors ligne).
  ///
  /// [force] : vérification demandée par l'utilisateur. Elle interroge le
  /// serveur tout de suite, repropose une version écartée par « Plus tard »,
  /// et LÈVE une exception si le serveur est injoignable.
  Future<UpdateInfo?> available({bool force = false});

  /// Lance l'installation (ouvre le téléchargement de l'APK).
  Future<void> install(UpdateInfo update);

  /// « Plus tard » : ne plus proposer CETTE version.
  Future<void> dismiss(UpdateInfo update);
}

/// Source par défaut : la vraie sur Android, aucune ailleurs (l'APK ne
/// s'installe que sur Android ; les tests n'appellent ainsi jamais le réseau).
UpdateSource? defaultUpdateSource() =>
    Platform.isAndroid ? const WebUpdateSource() : null;

/// Lit le fichier de version publié sur la page du projet. ADAPTATEUR DEVICE.
///
/// Une demande par heure au plus, et seulement quand l'accueil s'affiche :
/// rien ne tourne en arrière-plan. La dernière réponse est gardée, pour que le
/// bandeau reste visible entre deux vérifications.
class WebUpdateSource implements UpdateSource {
  const WebUpdateSource();

  static const _kLastCheck = 'update.lastCheckMs';
  static const _kLastBody = 'update.lastBody';
  static const _kDismissed = 'update.dismissedBuild';

  @override
  Future<UpdateInfo?> available({bool force = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      if (force ||
          updateCheckDue(lastCheckMs: prefs.getInt(_kLastCheck), nowMs: now)) {
        final res = await http
            .get(Uri.parse(kUpdateInfoUrl))
            .timeout(const Duration(seconds: 8));
        if (res.statusCode == 200) {
          await prefs.setString(_kLastBody, res.body);
          await prefs.setInt(_kLastCheck, now);
        } else if (force) {
          throw Exception('réponse ${res.statusCode}');
        }
      }
      final update = parseUpdate(prefs.getString(_kLastBody) ?? '',
          currentBuild: kAppBuild);
      if (update == null || force) return update;
      return update.build <= (prefs.getInt(_kDismissed) ?? 0) ? null : update;
    } catch (e) {
      logWarn('vérification de mise à jour', e); // hors ligne : on réessaiera
      if (force) rethrow;
      return null;
    }
  }

  @override
  Future<void> install(UpdateInfo update) async {
    try {
      // Le navigateur télécharge l'APK ; Android vérifie ensuite qu'il est
      // signé par la même clé que l'app installée avant de le remplacer.
      await launchUrl(Uri.parse(update.url),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      logWarn('ouverture de la mise à jour', e);
    }
  }

  @override
  Future<void> dismiss(UpdateInfo update) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDismissed, update.build);
  }
}
