import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:friends_localizer/mesh/scheduler.dart';
import 'package:friends_localizer/server/channel_registry.dart';
import 'package:friends_localizer/server/server.dart';
import 'package:friends_localizer/server/relay_hub.dart';
import 'package:friends_localizer/ui/store.dart';
import 'package:friends_localizer/ui/real_repository.dart';
import 'package:friends_localizer/ui/models.dart';

Future<void> _wait([int ms = 400]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  late dynamic server;
  late String ws;

  Future<dynamic> serve([int port = 0]) {
    final sched = VirtualScheduler();
    return io.serve(
        buildServer(
            hub: RelayHub(
                scheduler: sched,
                registry: ChannelRegistry(nowMs: sched.nowMs))),
        'localhost',
        port);
  }

  setUp(() async {
    server = await serve();
    ws = 'ws://localhost:${server.port}';
  });
  tearDown(() async => server.close(force: true));

  Future<RealRepository> user(String name,
      {double lat = 0, double lon = 0, Store? store}) async {
    final repo = await RealRepository.load(store ?? MemoryStore());
    await repo.createIdentity(name);
    repo.updateSettings(AppSettings(serverUrl: ws, myLat: lat, myLon: lon));
    return repo;
  }

  test('rendez-vous posé : je le vois, à ma position, avec mon prénom',
      () async {
    final alice = await user('Alice', lat: 48.5, lon: 2.5);
    final g = await alice.createGroup('Festival');
    expect(alice.meetingPoint(g.id), isNull);
    expect(await alice.setMeetingPoint(g.id, label: 'Tente'), isTrue);
    final spot = alice.meetingPoint(g.id)!;
    expect(spot.label, 'Tente');
    expect(spot.byName, 'Alice');
    expect(spot.point.latitude, closeTo(48.5, 1e-9));
    expect(spot.point.longitude, closeTo(2.5, 1e-9));
    await alice.dispose();
  });

  test('un ami connecté le reçoit aussitôt', () async {
    final alice = await user('Alice', lat: 48.5, lon: 2.5);
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await alice.ensureConnected();
    await bob.ensureConnected();
    await alice.refreshGroups(); // Alice connaît Bob, Bob connaît Alice
    await _wait();
    var notified = 0;
    bob.addListener(() => notified++);
    await alice.setMeetingPoint(g.id, label: 'Tente');
    await _wait(800);
    final spot = bob.meetingPoint(g.id);
    expect(spot, isNotNull);
    expect(spot!.label, 'Tente');
    expect(spot.byName, 'Alice');
    expect(spot.point.latitude, closeTo(48.5, 1e-9));
    expect(notified, greaterThan(0));
    await alice.dispose();
    await bob.dispose();
  });

  test('un ami qui arrive plus tard le trouve sur le relais', () async {
    final alice = await user('Alice', lat: 1, lon: 2);
    final g = await alice.createGroup('Festival');
    await alice.setMeetingPoint(g.id, label: 'Voiture');
    await _wait();
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await bob.refreshGroups();
    expect(bob.meetingPoint(g.id)?.label, 'Voiture');
    await alice.dispose();
    await bob.dispose();
  });

  test('le plus récent remplace l\'ancien, pour tout le monde', () async {
    final alice = await user('Alice', lat: 1, lon: 2);
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob', lat: 5, lon: 6);
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await alice.setMeetingPoint(g.id, label: 'Tente');
    await _wait();
    await bob.refreshGroups();
    await bob.setMeetingPoint(g.id, label: 'Scène');
    await _wait();
    await alice.refreshGroups();
    expect(alice.meetingPoint(g.id)!.label, 'Scène');
    expect(alice.meetingPoint(g.id)!.byName, 'Bob');
    expect(alice.meetingPoint(g.id)!.point.latitude, closeTo(5, 1e-9));
    expect(bob.meetingPoint(g.id)!.label, 'Scène');
    await alice.dispose();
    await bob.dispose();
  });

  test('retiré par l\'un : disparaît chez les autres', () async {
    final alice = await user('Alice', lat: 1, lon: 2);
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await alice.setMeetingPoint(g.id);
    await _wait();
    await bob.refreshGroups();
    expect(bob.meetingPoint(g.id), isNotNull);
    await bob.clearMeetingPoint(g.id);
    expect(bob.meetingPoint(g.id), isNull);
    await _wait();
    await alice.refreshGroups();
    expect(alice.meetingPoint(g.id), isNull);
    await alice.dispose();
    await bob.dispose();
  });

  test('gardé sur le téléphone : toujours là après relance, sans réseau',
      () async {
    final store = MemoryStore();
    final alice = await user('Alice', lat: 1, lon: 2, store: store);
    final g = await alice.createGroup('Festival');
    await alice.setMeetingPoint(g.id, label: 'Tente');
    await alice.dispose();
    await server.close(force: true);
    final again = await RealRepository.load(store);
    expect(again.meetingPoint(g.id)?.label, 'Tente');
    await again.dispose();
  });

  test('relais redémarré (mémoire vide) : republié à la synchronisation',
      () async {
    final alice = await user('Alice', lat: 1, lon: 2);
    final g = await alice.createGroup('Festival');
    await alice.setMeetingPoint(g.id, label: 'Tente');
    await _wait();
    final port = server.port as int;
    await server.close(force: true);
    server = await serve(port);
    await alice.refreshGroups();
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await bob.refreshGroups();
    expect(bob.meetingPoint(g.id)?.label, 'Tente');
    await alice.dispose();
    await bob.dispose();
  });

  test('quitter le groupe oublie son rendez-vous', () async {
    final alice = await user('Alice', lat: 1, lon: 2);
    final g = await alice.createGroup('Festival');
    await alice.setMeetingPoint(g.id);
    await alice.leaveGroup(g.id);
    expect(alice.meetingPoint(g.id), isNull);
    await alice.dispose();
  });
}
