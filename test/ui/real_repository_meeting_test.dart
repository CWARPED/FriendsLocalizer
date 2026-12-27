import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:friends_localizer/mesh/scheduler.dart';
import 'package:friends_localizer/server/channel_registry.dart';
import 'package:friends_localizer/server/server.dart';
import 'package:friends_localizer/server/relay_hub.dart';
import 'package:friends_localizer/ui/store.dart';
import 'package:friends_localizer/ui/real_repository.dart';
import 'package:friends_localizer/ui/models.dart';
import 'package:friends_localizer/ui/rally_actions.dart';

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

  group('ralliement', () {
    test('sonné : les autres membres connectés sont prévenus, pas moi',
        () async {
      final alice = await user('Alice', lat: 48.5, lon: 2.5);
      final g = await alice.createGroup('Festival');
      final bob = await user('Bob');
      await bob.joinFromInvite(alice.inviteFor(g.id));
      await alice.ensureConnected();
      await bob.ensureConnected();
      await alice.refreshGroups();
      await alice.setMeetingPoint(g.id, label: 'Tente');
      await _wait();
      final atBob = <RallyEvent>[];
      final atAlice = <RallyEvent>[];
      bob.onRally = atBob.add;
      alice.onRally = atAlice.add;
      expect(await alice.ringRally(g.id), isTrue);
      await _wait(800);
      expect(atBob.length, 1);
      expect(atBob.single.fromName, 'Alice');
      expect(atBob.single.label, 'Tente');
      expect(atBob.single.groupId, g.id);
      expect(atBob.single.groupName, 'Festival');
      expect(atAlice, isEmpty);
      await alice.dispose();
      await bob.dispose();
    });

    test('le service d\'arrière-plan (lecture seule) est prévenu aussi',
        () async {
      final alice = await user('Alice', lat: 1, lon: 2);
      final g = await alice.createGroup('Festival');
      final store = MemoryStore();
      final bob = await user('Bob', store: store);
      await bob.joinFromInvite(alice.inviteFor(g.id));
      await bob.refreshGroups();
      await alice.refreshGroups();
      await bob.dispose(); // écran fermé ; reste le service
      final service = await RealRepository.load(store, readOnly: true);
      await service.ensureConnected();
      await alice.ensureConnected();
      await alice.setMeetingPoint(g.id);
      await _wait();
      final got = <RallyEvent>[];
      service.onRally = got.add;
      await alice.ringRally(g.id);
      await _wait(800);
      expect(got.length, 1);
      expect(got.single.fromName, 'Alice');
      await alice.dispose();
      await service.dispose();
    });

    test('sans rendez-vous : rien n\'est envoyé', () async {
      final alice = await user('Alice');
      final g = await alice.createGroup('Festival');
      await alice.ensureConnected();
      expect(await alice.ringRally(g.id), isFalse);
      await alice.dispose();
    });

    test('hors ligne : refusé, on le sait', () async {
      final alice = await user('Alice', lat: 1, lon: 2);
      final g = await alice.createGroup('Festival');
      await alice.setMeetingPoint(g.id);
      await server.close(force: true);
      await _wait();
      expect(await alice.ringRally(g.id), isFalse);
      await alice.dispose();
    });
  });

  group('réponses au ralliement', () {
    /// Alice et Bob dans un groupe, connectés, rendez-vous posé par Alice.
    Future<(RealRepository, RealRepository, String)> pair(
        {Store? bobStore}) async {
      final alice = await user('Alice', lat: 48.5, lon: 2.5);
      final g = await alice.createGroup('Festival');
      final bob = await user('Bob', store: bobStore);
      await bob.joinFromInvite(alice.inviteFor(g.id));
      await alice.ensureConnected();
      await bob.ensureConnected();
      await alice.refreshGroups();
      await alice.setMeetingPoint(g.id, label: 'Tente');
      await _wait();
      return (alice, bob, g.id);
    }

    test('ralliement en cours : visible des deux côtés, sans réponse', () async {
      final (alice, bob, g) = await pair();
      expect(alice.rally(g), isNull);
      await alice.ringRally(g);
      await _wait(800);
      final mine = alice.rally(g)!;
      expect(mine.mine, isTrue);
      expect(mine.label, 'Tente');
      final his = bob.rally(g)!;
      expect(his.mine, isFalse);
      expect(his.callerName, 'Alice');
      expect(his.myAnswer, isNull);
      expect(his.coming, isEmpty);
      expect(his.notComing, isEmpty);
      await alice.dispose();
      await bob.dispose();
    });

    test('« j\'arrive » : celui qui a sonné le voit', () async {
      final (alice, bob, g) = await pair();
      await alice.ringRally(g);
      await _wait(800);
      expect(await bob.answerRally(g, true), isTrue);
      expect(bob.rally(g)!.myAnswer, isTrue);
      await _wait(800);
      expect(alice.rally(g)!.coming, ['Bob']);
      expect(alice.rally(g)!.notComing, isEmpty);
      await alice.dispose();
      await bob.dispose();
    });

    test('on peut changer d\'avis : la dernière réponse compte', () async {
      final (alice, bob, g) = await pair();
      await alice.ringRally(g);
      await _wait(800);
      await bob.answerRally(g, true);
      await bob.answerRally(g, false);
      await _wait(800);
      expect(alice.rally(g)!.coming, isEmpty);
      expect(alice.rally(g)!.notComing, ['Bob']);
      expect(bob.rally(g)!.myAnswer, isFalse);
      await alice.dispose();
      await bob.dispose();
    });

    test('un troisième membre voit la réponse des autres', () async {
      final (alice, bob, g) = await pair();
      final carol = await user('Carol');
      await carol.joinFromInvite(alice.inviteFor(g));
      await carol.ensureConnected();
      await alice.refreshGroups();
      await bob.refreshGroups();
      await carol.refreshGroups();
      await _wait();
      await alice.ringRally(g);
      await _wait(800);
      await bob.answerRally(g, true);
      await _wait(800);
      expect(carol.rally(g)!.coming, ['Bob']);
      await alice.dispose();
      await bob.dispose();
      await carol.dispose();
    });

    test('sans ralliement en cours : rien à répondre', () async {
      final (alice, bob, g) = await pair();
      expect(await bob.answerRally(g, true), isFalse);
      await alice.dispose();
      await bob.dispose();
    });

    test('un nouveau ralliement repart de zéro', () async {
      final (alice, bob, g) = await pair();
      await alice.ringRally(g);
      await _wait(800);
      await bob.answerRally(g, true);
      await _wait(800);
      await bob.ringRally(g);
      await _wait(800);
      expect(alice.rally(g)!.callerName, 'Bob');
      expect(alice.rally(g)!.mine, isFalse);
      expect(alice.rally(g)!.coming, isEmpty);
      expect(bob.rally(g)!.mine, isTrue);
      await alice.dispose();
      await bob.dispose();
    });

    test('reçu écran éteint par le service : retrouvé en rouvrant l\'app',
        () async {
      final store = MemoryStore();
      final (alice, bob, g) = await pair(bobStore: store);
      await bob.dispose(); // écran fermé
      final service = await RealRepository.load(store, readOnly: true);
      await service.ensureConnected();
      await alice.ringRally(g);
      await _wait(800);
      // Bob rouvre l'app : son écran n'a jamais vu passer le message.
      final screen = await RealRepository.load(store);
      expect(screen.rally(g)?.callerName, 'Alice');
      await screen.ensureConnected();
      expect(await screen.answerRally(g, true), isTrue);
      await _wait(800);
      expect(alice.rally(g)!.coming, ['Bob']);
      await alice.dispose();
      await service.dispose();
      await screen.dispose();
    });

    test('quitter le groupe oublie son ralliement', () async {
      final (alice, bob, g) = await pair();
      await alice.ringRally(g);
      await _wait(800);
      await bob.leaveGroup(g);
      expect(bob.rally(g), isNull);
      await alice.dispose();
      await bob.dispose();
    });
  });

  group('rendez-vous supprimé : le ralliement est annulé', () {
    Future<(RealRepository, RealRepository, String)> ringing(
        {Store? bobStore}) async {
      final alice = await user('Alice', lat: 48.5, lon: 2.5);
      final g = await alice.createGroup('Festival');
      final bob = await user('Bob', store: bobStore);
      await bob.joinFromInvite(alice.inviteFor(g.id));
      await alice.ensureConnected();
      await bob.ensureConnected();
      await alice.refreshGroups();
      await alice.setMeetingPoint(g.id, label: 'Tente');
      await _wait();
      await alice.ringRally(g.id);
      await _wait(800);
      return (alice, bob, g.id);
    }

    test('supprimé par celui qui a sonné : annulé chez tous, et signalé',
        () async {
      final (alice, bob, g) = await ringing();
      expect(bob.rally(g), isNotNull);
      final cancelled = <(String, int)>[];
      bob.onRallyCancelled = (id, ts) => cancelled.add((id, ts));
      final ts = bob.rally(g)!.timestampMs;
      await alice.clearMeetingPoint(g);
      expect(alice.rally(g), isNull);
      await _wait(800);
      expect(bob.rally(g), isNull);
      expect(cancelled, [(g, ts)]);
      expect(await bob.answerRally(g, true), isFalse);
      await alice.dispose();
      await bob.dispose();
    });

    test('supprimé par un autre membre : annulé aussi chez celui qui a sonné',
        () async {
      final (alice, bob, g) = await ringing();
      await bob.refreshGroups(); // Bob connaît le rendez-vous
      await bob.clearMeetingPoint(g);
      await _wait(800);
      expect(alice.rally(g), isNull);
      expect(bob.rally(g), isNull);
      await alice.dispose();
      await bob.dispose();
    });

    test('le service d\'arrière-plan annule aussi (notification à retirer)',
        () async {
      final store = MemoryStore();
      final (alice, bob, g) = await ringing(bobStore: store);
      await bob.dispose();
      final service = await RealRepository.load(store, readOnly: true);
      await service.ensureConnected();
      expect(service.rally(g), isNotNull);
      final cancelled = <String>[];
      service.onRallyCancelled = (id, _) => cancelled.add(id);
      await alice.clearMeetingPoint(g);
      await _wait(800);
      expect(cancelled, [g]);
      // En rouvrant l'app : plus de ralliement.
      final screen = await RealRepository.load(store);
      expect(screen.rally(g), isNull);
      await alice.dispose();
      await service.dispose();
      await screen.dispose();
    });

    test('appris plus tard par le relais : annulé à la synchronisation',
        () async {
      final (alice, bob, g) = await ringing();
      await bob.suspend(); // Bob n'est plus connecté en direct
      await alice.clearMeetingPoint(g);
      await _wait(800);
      expect(bob.rally(g), isNotNull);
      await bob.refreshGroups();
      expect(bob.rally(g), isNull);
      await alice.dispose();
      await bob.dispose();
    });

    test('rendez-vous déplacé : le ralliement continue', () async {
      final (alice, bob, g) = await ringing();
      await alice.setMeetingPoint(g, label: 'Scène');
      await _wait(800);
      expect(bob.rally(g), isNotNull);
      await alice.dispose();
      await bob.dispose();
    });

    test('nouveau rendez-vous puis nouveau ralliement : de nouveau actif',
        () async {
      final (alice, bob, g) = await ringing();
      await alice.clearMeetingPoint(g);
      await _wait(800);
      await alice.setMeetingPoint(g, label: 'Scène');
      await _wait();
      expect(await alice.ringRally(g), isTrue);
      await _wait(800);
      expect(bob.rally(g)?.label, 'Scène');
      await alice.dispose();
      await bob.dispose();
    });
  });

  group('celui qui a sonné est prévenu des réponses', () {
    Future<(RealRepository, RealRepository, String)> ringing() async {
      final alice = await user('Alice', lat: 48.5, lon: 2.5);
      final g = await alice.createGroup('Festival');
      final bob = await user('Bob');
      await bob.joinFromInvite(alice.inviteFor(g.id));
      await alice.ensureConnected();
      await bob.ensureConnected();
      await alice.refreshGroups();
      await alice.setMeetingPoint(g.id, label: 'Tente');
      await _wait();
      await alice.ringRally(g.id);
      await _wait(800);
      return (alice, bob, g.id);
    }

    test('une réponse : un signal, avec qui, quoi et où', () async {
      final (alice, bob, g) = await ringing();
      final got = <RallyAnswerEvent>[];
      alice.onRallyAnswer = got.add;
      await bob.answerRally(g, true);
      await _wait(800);
      expect(got.length, 1);
      expect(got.single.fromName, 'Bob');
      expect(got.single.coming, isTrue);
      expect(got.single.label, 'Tente');
      expect(got.single.groupName, 'Festival');
      expect(got.single.groupId, g);
      await alice.dispose();
      await bob.dispose();
    });

    test('changement d\'avis : nouveau signal ; même réponse : rien', () async {
      final (alice, bob, g) = await ringing();
      final got = <RallyAnswerEvent>[];
      alice.onRallyAnswer = got.add;
      await bob.answerRally(g, true);
      await _wait(800);
      await bob.answerRally(g, true);
      await _wait(800);
      expect(got.length, 1);
      await bob.answerRally(g, false);
      await _wait(800);
      expect(got.map((e) => e.coming), [true, false]);
      await alice.dispose();
      await bob.dispose();
    });

    test('les autres membres ne sont pas dérangés', () async {
      final (alice, bob, g) = await ringing();
      final carol = await user('Carol');
      await carol.joinFromInvite(alice.inviteFor(g));
      await carol.ensureConnected();
      await _wait(2500);
      final atCarol = <RallyAnswerEvent>[];
      carol.onRallyAnswer = atCarol.add;
      await bob.answerRally(g, true);
      await _wait(800);
      expect(atCarol, isEmpty);
      await alice.dispose();
      await bob.dispose();
      await carol.dispose();
    });
  });

  group('réponse depuis la notification (app fermée)', () {
    test('« J\'arrive » touché : la réponse part et se retrouve dans l\'app',
        () async {
      final alice = await user('Alice', lat: 48.5, lon: 2.5);
      final g = await alice.createGroup('Festival');
      final store = MemoryStore();
      final bob = await user('Bob', store: store);
      await bob.joinFromInvite(alice.inviteFor(g.id));
      await alice.ensureConnected();
      await bob.ensureConnected();
      await alice.refreshGroups();
      await alice.setMeetingPoint(g.id, label: 'Tente');
      await _wait();
      await alice.ringRally(g.id);
      await _wait(800);
      await bob.dispose(); // app fermée : il ne reste que la notification

      expect(await answerRallyFromNotification(store, g.id, true), isTrue);
      await _wait(800);
      expect(alice.rally(g.id)!.coming, ['Bob']);

      final reopened = await RealRepository.load(store);
      expect(reopened.rally(g.id)!.myAnswer, isTrue);
      // Le dépôt de passage n'a touché ni aux groupes ni à l'identité.
      expect(reopened.groups.length, 1);
      expect(reopened.identity!.name, 'Bob');
      await alice.dispose();
      await reopened.dispose();
    });

    test('relais injoignable : on sait que ce n\'est pas parti', () async {
      final alice = await user('Alice', lat: 1, lon: 2);
      final g = await alice.createGroup('Festival');
      final store = MemoryStore();
      final bob = await user('Bob', store: store);
      await bob.joinFromInvite(alice.inviteFor(g.id));
      await alice.ensureConnected();
      await bob.ensureConnected();
      await alice.refreshGroups();
      await alice.setMeetingPoint(g.id);
      await _wait();
      await alice.ringRally(g.id);
      await _wait(800);
      await bob.dispose();
      await alice.dispose();
      await server.close(force: true);
      expect(await answerRallyFromNotification(store, g.id, true), isFalse);
    });
  });
}
