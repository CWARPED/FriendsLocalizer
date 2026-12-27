import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:friends_localizer/crypto/envelope.dart';
import 'package:friends_localizer/mesh/scheduler.dart';
import 'package:friends_localizer/server/channel_registry.dart';
import 'package:friends_localizer/server/server.dart';
import 'package:friends_localizer/server/relay_hub.dart';
import 'package:friends_localizer/net/server_gateway_transport.dart';

const chanA = '00112233445566778899aabbccddeeff';
const chanB = 'ffeeddccbbaa99887766554433221100';
const tokA = 'tokenAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
const tokB = 'tokenBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB';

Uint8List buildFrame(int id, int ttl) => Envelope(
      msgId: Uint8List(16)..[0] = id, type: 1, ttl: ttl, timestampMs: 0,
      senderPub: Uint8List(32), ciphertext: Uint8List.fromList([1, 2, 3]),
      signature: Uint8List(64)).toBytes();

void main() {
  late dynamic server;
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
  });
  tearDown(() async => server.close(force: true));

  test('une trame arrive aux abonnés du même canal, pas aux autres', () async {
    final a = ServerGatewayTransport('ws://localhost:$port/relay')
      ..setSubscriptions([(chanA, tokA)]);
    final b = ServerGatewayTransport('ws://localhost:$port/relay')
      ..setSubscriptions([(chanA, tokA)]);
    final c = ServerGatewayTransport('ws://localhost:$port/relay')
      ..setSubscriptions([(chanB, tokB)]);
    final gotB = <Uint8List>[];
    final gotC = <Uint8List>[];
    b.onFrame = gotB.add;
    c.onFrame = gotC.add;
    await a.start();
    await b.start();
    await c.start();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    a.send(buildFrame(1, 8));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(gotB.length, 1);
    expect(Envelope.fromBytes(gotB.first).ttl, 7);
    expect(gotC, isEmpty);
    await a.stop();
    await b.stop();
    await c.stop();
  });

  test('s\'abonner après coup (groupe rejoint à chaud) suffit', () async {
    final a = ServerGatewayTransport('ws://localhost:$port/relay')
      ..setSubscriptions([(chanA, tokA)]);
    final b = ServerGatewayTransport('ws://localhost:$port/relay');
    final gotB = <Uint8List>[];
    b.onFrame = gotB.add;
    await a.start();
    await b.start();
    b.setSubscriptions([(chanA, tokA)]);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    a.send(buildFrame(2, 8));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(gotB.length, 1);
    await a.stop();
    await b.stop();
  });

  test('isConnected et onState reflètent la connexion', () async {
    final t = ServerGatewayTransport('ws://localhost:$port/relay');
    final states = <LinkState>[];
    t.onState = states.add;
    expect(t.isConnected, isFalse);
    await t.start();
    expect(t.isConnected, isTrue);
    await t.stop();
    expect(t.isConnected, isFalse);
    expect(states,
        [LinkState.connecting, LinkState.connected, LinkState.stopped]);
  });

  test('relais injoignable : état « waiting », pas d\'exception', () async {
    final t = ServerGatewayTransport('ws://localhost:1/relay');
    await t.start();
    expect(t.isConnected, isFalse);
    expect(t.state, LinkState.waiting);
    await t.stop();
    expect(t.state, LinkState.stopped);
  });
}
