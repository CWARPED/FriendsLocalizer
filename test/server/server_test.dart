import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf_io.dart' as io;
import 'package:web_socket_channel/io.dart';
import 'package:friends_localizer/crypto/envelope.dart';
import 'package:friends_localizer/mesh/scheduler.dart';
import 'package:friends_localizer/server/channel_registry.dart';
import 'package:friends_localizer/server/relay_hub.dart';
import 'package:friends_localizer/server/server.dart';

const chanA = '00112233445566778899aabbccddeeff';
const tokA = 'tokenAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
const tokB = 'tokenBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB';
final slot = 'ab' * 32;

void main() {
  late dynamic server;
  late String base;
  late int port;

  setUp(() async {
    final sched = VirtualScheduler();
    server = await io.serve(
        buildServer(
            hub: RelayHub(
                scheduler: sched,
                registry: ChannelRegistry(nowMs: sched.nowMs))),
        'localhost',
        0);
    port = server.port as int;
    base = 'http://localhost:$port';
  });
  tearDown(() async => server.close(force: true));

  Map<String, String> auth(String t) => {'authorization': 'Bearer $t'};

  test('/health répond ok', () async {
    expect((await http.get(Uri.parse('$base/health'))).body, 'ok');
  });

  test('annuaire : dépôt puis lecture avec le jeton', () async {
    final put = await http.put(Uri.parse('$base/directory/$chanA/$slot'),
        headers: auth(tokA), body: Uint8List.fromList([9, 8, 7]));
    expect(put.statusCode, 204);
    final get = await http.get(Uri.parse('$base/directory/$chanA'),
        headers: auth(tokA));
    expect(get.statusCode, 200);
    expect(json.decode(get.body), [
      base64.encode([9, 8, 7])
    ]);
  });

  test('annuaire : sans jeton 401, mauvais jeton 403, trop gros 413', () async {
    await http.put(Uri.parse('$base/directory/$chanA/$slot'),
        headers: auth(tokA), body: Uint8List(3));
    expect(
        (await http.get(Uri.parse('$base/directory/$chanA'))).statusCode, 401);
    expect(
        (await http.get(Uri.parse('$base/directory/$chanA'),
                headers: auth(tokB)))
            .statusCode,
        403);
    expect(
        (await http.put(Uri.parse('$base/directory/$chanA/$slot'),
                headers: auth(tokA), body: Uint8List(5000)))
            .statusCode,
        413);
  });

  test('relais WebSocket : abonnement puis trame relayée', () async {
    final a = IOWebSocketChannel.connect('ws://localhost:$port/relay');
    final b = IOWebSocketChannel.connect('ws://localhost:$port/relay');
    final c = IOWebSocketChannel.connect('ws://localhost:$port/relay');
    await Future.wait([a.ready, b.ready, c.ready]);
    final gotB = <dynamic>[];
    final gotC = <dynamic>[];
    b.stream.listen(gotB.add);
    c.stream.listen(gotC.add);
    final sub = json.encode({
      'sub': [
        [chanA, tokA]
      ]
    });
    a.sink.add(sub);
    b.sink.add(sub);
    // c ne s'abonne pas.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    a.sink.add(Envelope(
      msgId: Uint8List(16),
      type: 1,
      ttl: 8,
      timestampMs: 0,
      senderPub: Uint8List(32),
      ciphertext: Uint8List(3),
      signature: Uint8List(64),
    ).toBytes());
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(gotB.length, 1);
    expect(gotC, isEmpty);
    await a.sink.close();
    await b.sink.close();
    await c.sink.close();
  });
}
