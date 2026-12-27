import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app/log.dart';
import '../net/url.dart';
import 'real_repository.dart';
import 'secure_store.dart';

/// Message envoyé par l'écran au service quand les groupes / le relais changent.
const String kFestivalReload = 'reload';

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
        await repo.ensureConnected(); // connecte au relais + commence à répondre
        _repo = repo;
      } while (_reloadAgain);
    } catch (e) {
      logWarn('chargement du mode festival', e);
    } finally {
      _loading = false;
    }
  }

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) => _reload();

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Idempotent ; ne lève jamais ; reconnecte si la connexion est tombée.
    final repo = _repo;
    if (repo == null) {
      _reload(); // le premier chargement a échoué : on réessaie
    } else {
      repo.ensureConnected();
    }
  }

  @override
  void onReceiveData(Object data) {
    if (data == kFestivalReload) _reload();
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    await _repo?.dispose();
    _repo = null;
  }
}
