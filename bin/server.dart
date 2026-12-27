// FriendsLocalizer relay — Copyright (C) 2026 CWARP
// This program is free software: you can redistribute it and/or modify it under
// the terms of the GNU Affero General Public License as published by the Free
// Software Foundation, either version 3 of the License, or (at your option) any
// later version. See the LICENSE file for details.
import 'dart:async';
import 'dart:io';
import 'package:shelf/shelf_io.dart' as io;
import 'package:friends_localizer/mesh/real_scheduler.dart';
import 'package:friends_localizer/server/channel_registry.dart';
import 'package:friends_localizer/server/server.dart';
import 'package:friends_localizer/server/relay_hub.dart';

Future<void> main(List<String> args) async {
  final scheduler = RealScheduler();
  final hub = RelayHub(
    scheduler: scheduler,
    registry: ChannelRegistry(nowMs: scheduler.nowMs),
  );
  // Vide régulièrement le cache anti-doublon (sinon la mémoire grossit).
  Timer.periodic(const Duration(minutes: 1), (_) => hub.purge());
  final handler = buildServer(hub: hub);
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final server = await io.serve(handler, InternetAddress.anyIPv4, port);
  // ignore: avoid_print
  print('FriendsLocalizer relay on ${server.address.host}:${server.port}');
  // Arrêt propre quand le conteneur est stoppé (sinon Docker attend 10 s puis tue).
  for (final signal in [ProcessSignal.sigterm, ProcessSignal.sigint]) {
    signal.watch().listen((_) async {
      await server.close(force: true);
      exit(0);
    });
  }
}
