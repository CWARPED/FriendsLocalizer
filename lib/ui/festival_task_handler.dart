import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app/log.dart';
import '../net/url.dart';
import 'festival_deadline.dart';
import 'rally_notifier.dart';
import 'real_repository.dart';
import 'secure_store.dart';

/// Message envoyé par l'écran au service quand les groupes / le relais changent.
const String kFestivalReload = 'reload';

/// Message envoyé par l'écran quand l'heure d'arrêt automatique change.
const String kFestivalDeadline = 'deadline';

/// Point d'entrée de l'isolate d'arrière-plan. DOIT être une fonction top-level
/// annotée `vm:entry-point`, sinon le service ne démarre pas.
@pragma('vm:entry-point')
void startFestivalTask() {
  FlutterForegroundTask.setTaskHandler(FestivalTaskHandler());
}

/// Cerveau du « mode festival » : tourne dans l'isolate d'arrière-plan tenu en
/// vie par le service avant-plan. Il refait, hors écran, ce que l'app fait au
/// premier plan (RealRepository + ensureConnected) pour répondre aux demandes de
/// localisation avec le vrai GPS.
///
/// Son dépôt est en LECTURE SEULE : seul l'écran écrit le stockage. Quand
/// l'écran change quelque chose (groupe rejoint, relais…), il envoie
/// [kFestivalReload] et le service recharge tout.
///
/// ADAPTATEUR DEVICE : non testé unitairement (service natif).
class FestivalTaskHandler extends TaskHandler {
  RealRepository? _repo;
  bool _loading = false;
  bool _reloadAgain = false;

  /// Heure d'arrêt automatique (`null` = sans limite).
  int? _untilMs;
  bool _stopping = false;

  Future<void> _readDeadline() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload(); // écrit par l'écran, dans un autre isolate
      _untilMs = prefs.getInt(kFestivalUntilKey);
    } catch (e) {
      logWarn('lecture de l\'heure d\'arrêt', e);
    }
  }

  /// Durée écoulée : le service s'arrête de lui-même. Vérifié sur le réveil
  /// existant (toutes les 30 s) : aucun minuteur en plus, donc aucun coût.
  Future<bool> _stopIfExpired() async {
    if (_stopping) return true;
    if (!festivalExpired(_untilMs, DateTime.now().millisecondsSinceEpoch)) {
      return false;
    }
    _stopping = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kFestivalEnabledKey, false); // pas de relance
      await prefs.remove(kFestivalUntilKey);
    } catch (e) {
      logWarn('arrêt automatique', e);
    }
    final repo = _repo;
    _repo = null;
    await repo?.dispose();
    await FlutterForegroundTask.stopService();
    return true;
  }

  Future<void> _reload() async {
    if (_loading) {
      _reloadAgain = true; // un changement est arrivé pendant le chargement
      return;
    }
    _loading = true;
    try {
      do {
        _reloadAgain = false;
        final old = _repo;
        _repo = null;
        await old?.dispose();
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload(); // cet isolate a son propre cache des préférences
        final repo = await RealRepository.load(
            await openStore(prefs, migrate: false),
            readOnly: true,
            defaultRelayUrl: kDefaultRelayUrl);
        // Écran éteint, c'est ce service qui reçoit le ralliement d'un ami.
        repo.onRally = RallyNotifier.show;
        repo.onRallyCancelled = RallyNotifier.cancel;
        repo.onRallyAnswer = RallyNotifier.showAnswer;
        await repo.ensureConnected(); // connecte au relais + commence à répondre
        if (_stopping) {
          await repo.dispose(); // durée écoulée pendant le chargement
          return;
        }
        _repo = repo;
      } while (_reloadAgain);
    } catch (e) {
      logWarn('chargement du mode festival', e);
    } finally {
      _loading = false;
    }
  }

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    await _readDeadline();
    // Relancé après un redémarrage du téléphone alors que la durée est passée.
    if (await _stopIfExpired()) return;
    await _reload();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    _tick();
  }

  Future<void> _tick() async {
    if (await _stopIfExpired()) return;
    // Idempotent ; ne lève jamais ; reconnecte si la connexion est tombée.
    final repo = _repo;
    if (repo == null) {
      await _reload(); // le premier chargement a échoué : on réessaie
    } else {
      await repo.ensureConnected();
    }
  }

  @override
  void onReceiveData(Object data) {
    if (data == kFestivalReload) _reload();
    if (data == kFestivalDeadline) _readDeadline().then((_) => _stopIfExpired());
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    await _repo?.dispose();
    _repo = null;
  }
}
