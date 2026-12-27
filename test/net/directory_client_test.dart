import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:friends_localizer/mesh/scheduler.dart';
import 'package:friends_localizer/net/directory_client.dart';
import 'package:friends_localizer/server/channel_registry.dart';
import 'package:friends_localizer/server/relay_hub.dart';
import 'package:friends_localizer/server/server.dart';

const chanA = '00112233445566778899aabbccddeeff';
const tokA = 'tokenAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
const tokB = 'tokenBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB';
final slot = 'ab' * 32;

void main() {
  late dynamic server;
  late DirectoryClient client;

  setUp(() async {
    final sched = VirtualScheduler();
    server = await io.serve(
        buildServer(
            hub: RelayHub(
                scheduler: sched,
                registry: ChannelRegistry(nowMs: sched.nowMs))),
        'localhost',
        0);
    client = DirectoryClient('http://localhost:${server.port}');
  });
  tearDown(() async {
    client.close();
    await server.close(force: true);
  });

  test('publier puis lire ses fiches ; retirer', () async {
    final card = Uint8List.fromList([1, 2, 3, 4]);
    expect(
        await client.publish(
            channel: chanA, token: tokA, slot: slot, card: card),
        isTrue);
    expect(await client.cards(channel: chanA, token: tokA), [card]);
    await client.remove(channel: chanA, token: tokA, slot: slot);
    expect(await client.cards(channel: chanA, token: tokA), isEmpty);
  });

  test('mauvais jeton : rien à lire, publication refusée', () async {
    await client.publish(
        channel: chanA, token: tokA, slot: slot, card: Uint8List(3));
    expect(await client.cards(channel: chanA, token: tokB), isEmpty);
    expect(
        await client.publish(
            channel: chanA, token: tokB, slot: slot, card: Uint8List(3)),
        isFalse);
  });

  test('relais injoignable : lève dans le délai imparti', () async {
    final dead = DirectoryClient('http://localhost:1',
        timeout: const Duration(seconds: 2));
    expect(() => dead.cards(channel: chanA, token: tokA), throwsA(anything));
  });

  test('connexion morte (relais redémarré) : l\'appel est rejoué une fois',
      () async {
    var calls = 0;
    final flaky = DirectoryClient('http://relais',
        client: MockClient((req) async {
      if (++calls == 1) throw http.ClientException('connexion fermée');
      return http.Response('', 204);
    }));
    expect(
        await flaky.publish(
            channel: chanA,
            token: tokA,
            slot: slot,
            card: Uint8List.fromList([1])),
        isTrue);
    expect(calls, 2);
  });

  test('relais vraiment injoignable : l\'erreur remonte après le second essai',
      () async {
    var calls = 0;
    final dead = DirectoryClient('http://relais',
        client: MockClient((req) async {
      calls++;
      throw http.ClientException('injoignable');
    }));
    await expectLater(dead.cards(channel: chanA, token: tokA),
        throwsA(isA<http.ClientException>()));
    expect(calls, 2);
  });
}
