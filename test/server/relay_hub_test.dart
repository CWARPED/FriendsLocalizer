import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/crypto/envelope.dart';
import 'package:friends_localizer/mesh/scheduler.dart';
import 'package:friends_localizer/server/channel_registry.dart';
import 'package:friends_localizer/server/relay_hub.dart';

const chanA = '00112233445566778899aabbccddeeff';
const chanB = 'ffeeddccbbaa99887766554433221100';
const tokA = 'tokenAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
const tokB = 'tokenBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB';

Uint8List frame(int id, {int ttl = 8, int size = 3}) => Envelope(
      msgId: Uint8List(16)..[0] = id,
      type: 1,
      ttl: ttl,
      timestampMs: 0,
      senderPub: Uint8List(32),
      ciphertext: Uint8List(size),
      signature: Uint8List(64),
    ).toBytes();

void main() {
  late VirtualScheduler sched;
  late RelayHub hub;

  setUp(() {
    sched = VirtualScheduler();
    hub = RelayHub(
        scheduler: sched,
        registry: ChannelRegistry(nowMs: sched.nowMs),
        burst: 3,
        framesPerSecond: 1,
        maxFrameBytes: 400);
  });

  (int, List<Uint8List>) client(List<(String, String)> subs) {
    final got = <Uint8List>[];
    final id = hub.connect(got.add);
    hub.subscribe(id, subs);
    return (id, got);
  }

  test('une trame ne va qu\'aux abonnés du même canal, TTL décrémenté', () {
    final (a, gotA) = client([(chanA, tokA)]);
    final (_, gotA2) = client([(chanA, tokA)]);
    final (_, gotB) = client([(chanB, tokB)]);
    hub.ingest(a, frame(1));
    expect(gotA, isEmpty); // pas d'écho à l'émetteur
    expect(gotA2.length, 1);
    expect(Envelope.fromBytes(gotA2.first).ttl, 7);
    expect(gotB, isEmpty); // autre groupe : rien
  });

  test('sans abonnement valide : on n\'envoie rien et on ne reçoit rien', () {
    final (a, _) = client([(chanA, tokA)]);
    final (intrus, gotIntrus) = client([(chanA, tokB)]); // mauvais jeton
    final (_, gotA2) = client([(chanA, tokA)]);
    hub.ingest(intrus, frame(1));
    expect(gotA2, isEmpty);
    hub.ingest(a, frame(2));
    expect(gotA2.length, 1);
    expect(gotIntrus, isEmpty);
  });

  test('doublon et TTL épuisé ne sont pas relayés', () {
    final (a, _) = client([(chanA, tokA)]);
    final (_, got) = client([(chanA, tokA)]);
    hub.ingest(a, frame(1));
    hub.ingest(a, frame(1));
    hub.ingest(a, frame(2, ttl: 1));
    expect(got.length, 1);
  });

  test('trame trop grosse jetée', () {
    final (a, _) = client([(chanA, tokA)]);
    final (_, got) = client([(chanA, tokA)]);
    hub.ingest(a, frame(1, size: 500));
    expect(got, isEmpty);
  });

  test('débit limité par connexion, puis rechargé avec le temps', () {
    final (a, _) = client([(chanA, tokA)]);
    final (_, got) = client([(chanA, tokA)]);
    for (var i = 1; i <= 6; i++) {
      hub.ingest(a, frame(i));
    }
    expect(got.length, 3); // réserve de 3
    sched.advance(2000); // +2 trames
    for (var i = 10; i <= 15; i++) {
      hub.ingest(a, frame(i));
    }
    expect(got.length, 5);
  });

  test('déconnexion : plus de livraison', () {
    final (a, _) = client([(chanA, tokA)]);
    final (b, got) = client([(chanA, tokA)]);
    hub.disconnect(b);
    hub.ingest(a, frame(1));
    expect(got, isEmpty);
    expect(hub.connectionCount, 1);
  });
}
