import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:friends_localizer/app/onboarding.dart';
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

  setUp(() async {
    final sched = VirtualScheduler();
    server = await io.serve(
        buildServer(
            hub: RelayHub(
                scheduler: sched,
                registry: ChannelRegistry(nowMs: sched.nowMs))),
        'localhost',
        0);
    // URL serveur SANS /relay : l'appli doit l'ajouter elle-même (relayWsUrl).
    ws = 'ws://localhost:${server.port}';
  });
  tearDown(() async => server.close(force: true));

  Future<RealRepository> user(String name,
      {double lat = 0, double lon = 0, String? relay}) async {
    final repo = await RealRepository.load(MemoryStore());
    await repo.createIdentity(name);
    repo.updateSettings(
        AppSettings(serverUrl: relay ?? ws, myLat: lat, myLon: lon));
    return repo;
  }

  test('deux dépôts réels se localisent via le relais local', () async {
    final alice = await user('Alice', lat: 48.0, lon: 2.0);
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob', lat: 10.0, lon: 20.0);
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await alice.ensureConnected();
    await bob.ensureConnected();
    await alice.refreshGroups(); // Alice apprend la clé de Bob
    expect(alice.relayStatus, RelayStatus.connected);
    expect(alice.members(g.id).map((m) => m.name), contains('Bob'));

    final bobId = bob.identity!.memberId;
    await alice.requestLocation(groupId: g.id, targetId: bobId);
    await _wait(800);
    final pos = alice.located(bobId);
    expect(pos, isNotNull);
    expect(pos!.point.latitude, closeTo(10.0, 1e-9));
    expect(pos.point.longitude, closeTo(20.0, 1e-9));
    await alice.dispose();
    await bob.dispose();
  });

  test('groupe rejoint APRÈS la connexion : localisable sans redémarrer',
      () async {
    final alice = await user('Alice');
    final bob = await user('Bob', lat: 5.0, lon: 6.0);
    // Les deux sont déjà connectés, sans aucun groupe.
    await alice.ensureConnected();
    await bob.ensureConnected();
    final g = await alice.createGroup('Tardif');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await _wait();
    await alice.refreshGroups();
    final bobId = bob.identity!.memberId;
    await alice.requestLocation(groupId: g.id, targetId: bobId);
    await _wait(800);
    expect(alice.located(bobId), isNotNull);
    await alice.dispose();
    await bob.dispose();
  });

  test('refreshGroups synchronise la liste sans ouvrir le radar', () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await bob.refreshGroups();
    await alice.refreshGroups();
    expect(alice.members(g.id).map((m) => m.name), contains('Bob'));
    expect(alice.groups.first.memberCount, 2);
    await alice.dispose();
    await bob.dispose();
  });

  test('l\'invitation transporte le relais : l\'invité n\'a rien à saisir',
      () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    final payload = alice.inviteFor(g.id);
    expect(GroupInvite.decode(payload).relayUrl, ws);

    final bob = await RealRepository.load(MemoryStore());
    await bob.createIdentity('Bob');
    expect(bob.relayStatus, RelayStatus.notConfigured);
    await bob.joinFromInvite(payload);
    expect(bob.settings.serverUrl, ws);
    await _wait();
    await alice.refreshGroups();
    expect(alice.members(g.id).map((m) => m.name), contains('Bob'));
    await alice.dispose();
    await bob.dispose();
  });

  test('un relais déjà configuré n\'est remplacé que sur demande', () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    final payload = alice.inviteFor(g.id);
    final bob = await user('Bob', relay: 'ws://autre-relais:9');
    await bob.joinFromInvite(payload);
    expect(bob.settings.serverUrl, 'ws://autre-relais:9');
    final carol = await user('Carol', relay: 'ws://autre-relais:9');
    await carol.joinFromInvite(payload, adoptRelay: true);
    expect(carol.settings.serverUrl, ws);
    await alice.dispose();
    await bob.dispose();
    await carol.dispose();
  });

  test('renommer : les autres voient le nouveau prénom', () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await bob.refreshGroups();
    await alice.refreshGroups();
    await bob.renameIdentity('Robert');
    await _wait();
    await alice.refreshGroups();
    final names = alice.members(g.id).map((m) => m.name);
    expect(names, contains('Robert'));
    expect(names, isNot(contains('Bob')));
    await alice.dispose();
    await bob.dispose();
  });

  test('quitter : les autres ne me voient plus dans le groupe', () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await bob.refreshGroups();
    await alice.refreshGroups();
    expect(alice.groups.first.memberCount, 2);
    await bob.leaveGroup(g.id);
    await _wait();
    await alice.refreshGroups();
    expect(alice.members(g.id).map((m) => m.name), isNot(contains('Bob')));
    await alice.dispose();
    await bob.dispose();
  });

  test('dépôt en lecture seule (service d\'arrière-plan) : n\'écrit jamais',
      () async {
    final store = MemoryStore();
    final ui = await RealRepository.load(store);
    await ui.createIdentity('Alice');
    ui.updateSettings(AppSettings(serverUrl: ws));
    final g1 = await ui.createGroup('Un');

    // Le service charge une copie à cet instant.
    final bg = await RealRepository.load(store, readOnly: true);
    expect(bg.groups.length, 1);

    // L'écran ajoute un groupe ; un ami rejoint le premier.
    await ui.createGroup('Deux');
    final bob = await user('Bob');
    await bob.joinFromInvite(ui.inviteFor(g1.id));
    await bob.refreshGroups();

    // Le service synchronise (il découvre Bob) : il ne doit PAS réécrire le
    // stockage avec sa liste ancienne à un seul groupe.
    await bg.refreshGroups();
    expect(bg.members(g1.id).map((m) => m.name), contains('Bob'));
    final saved = json.decode(store.getString('groups.json')!) as List;
    expect(saved.length, 2);
    await ui.dispose();
    await bg.dispose();
    await bob.dispose();
  });

  test('hors-ligne : ensureConnected et refreshGroups ne lèvent pas', () async {
    final alice = await user('Alice', relay: 'ws://localhost:1');
    await alice.createGroup('Festival');
    await alice.ensureConnected();
    await alice.refreshGroups();
    expect(alice.relayStatus, RelayStatus.offline);
    await alice.dispose();
  });

  test('nouveau membre : il apparaît aussitôt chez ceux déjà connectés',
      () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    await alice.ensureConnected();
    await alice.refreshGroups(); // synchronisation faite : la suivante est loin
    var notified = 0;
    alice.addListener(() => notified++);
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await _wait(1200);
    // Alice n'a rien demandé : la liste s'est mise à jour toute seule.
    expect(alice.members(g.id).map((m) => m.name), contains('Bob'));
    expect(notified, greaterThan(0));
    await alice.dispose();
    await bob.dispose();
  });

  test('nouveau membre : aussitôt localisable, sans rien actualiser', () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    await alice.ensureConnected();
    await alice.refreshGroups();
    final bob = await user('Bob', lat: 7.0, lon: 8.0);
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await _wait(1200);
    final bobId = bob.identity!.memberId;
    await alice.requestLocation(groupId: g.id, targetId: bobId);
    await _wait(800);
    expect(alice.located(bobId), isNotNull);
    await alice.dispose();
    await bob.dispose();
  });

  test('renommer : le nouveau prénom apparaît aussitôt chez les autres',
      () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await alice.ensureConnected();
    await bob.ensureConnected();
    await _wait(1200);
    await bob.renameIdentity('Robert');
    await _wait(2500);
    expect(alice.members(g.id).map((m) => m.name), contains('Robert'));
    await alice.dispose();
    await bob.dispose();
  });

  test('quitter : je disparais aussitôt chez les autres', () async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Festival');
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    await alice.ensureConnected();
    await bob.ensureConnected();
    await _wait(1200);
    expect(alice.members(g.id).map((m) => m.name), contains('Bob'));
    await bob.leaveGroup(g.id);
    await _wait(2500);
    expect(alice.members(g.id).map((m) => m.name), isNot(contains('Bob')));
    await alice.dispose();
    await bob.dispose();
  });
}
