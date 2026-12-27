import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'mesh/ble_transport.dart';
import 'net/url.dart';
import 'ui/app.dart';
import 'ui/app_scope.dart';
import 'ui/festival_mode.dart';
import 'ui/rally_notifier.dart';
import 'ui/real_repository.dart';
import 'ui/secure_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FestivalMode.init(); // prépare le service avant-plan (mode festival)
  final prefs = await SharedPreferences.getInstance();
  // Ouvre le stockage AVANT de relancer le service : la migration des clés
  // vers le coffre du système doit être finie quand il les lira.
  final store = await openStore(prefs);
  // Relance le mode festival s'il était actif avant de quitter (reste localisable).
  await FestivalMode.restoreIfEnabled();
  final repo = await RealRepository.load(
    store,
    bleFactory: Platform.isAndroid ? BleMeshTransport.new : null,
    defaultRelayUrl: kDefaultRelayUrl,
  );
  // Tout changement de groupes / relais fait à l'écran est répercuté au service.
  repo.onConfigChanged = FestivalMode.notifyReload;
  // Un ami sonne le ralliement : notification ; la toucher ouvre le groupe.
  repo.onRally = RallyNotifier.show;
  repo.onRallyCancelled = RallyNotifier.cancel;
  repo.onRallyAnswer = RallyNotifier.showAnswer;
  unawaited(RallyNotifier.init(handleTaps: true));
  unawaited(repo.ensureConnected());
  runApp(AppScope(repository: repo, child: const FriendsApp()));
}
