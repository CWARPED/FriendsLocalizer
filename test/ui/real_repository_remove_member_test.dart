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

  setUp(() async {
    final sched = VirtualScheduler();
    server = await io.serve(
        buildServer(
            hub: RelayHub(
                scheduler: sched,
                registry: ChannelRegistry(nowMs: sched.nowMs))),
        'localhost',
        0);
    ws = 'ws://localhost:${server.port}';
  });
  tearDown(() async => server.close(force: true));

  Future<RealRepository> user(String name) async {
    final repo = await RealRepository.load(MemoryStore());
    await repo.createIdentity(name);
    repo.updateSettings(AppSettings(serverUrl: ws));
    return repo;
  }

  List<String> names(RealRepository r, String g) =>
      r.members(g).map((m) => m.name).toList()..sort();

  String idOf(RealRepository r, String g, String name) =>
      r.members(g).firstWhere((m) => m.name == name).memberId;

  /// Alice, Bob et un Pierre « fantôme » (app désinstallée sans quitter),
  /// puis Pierre revenu avec une nouvelle identité : deux Pierre.
  Future<(RealRepository, RealRepository, RealRepository, String, String)>
      hellfest() async {
    final alice = await user('Alice');
    final g = await alice.createGroup('Hellfest');
    final bob = await user('Bob');
    await bob.joinFromInvite(alice.inviteFor(g.id));
    final old = await user('Pierre');
    await old.joinFromInvite(alice.inviteFor(g.id));
    await old.ensureConnected();
    await old.refreshGroups();
    final ghostId = old.identity!.memberId;
    await old.dispose(); // désinstallé : il ne dira jamais « je pars »
    final pierre = await user('Pierre');
    await pierre.joinFromInvite(alice.inviteFor(g.id));
    for (final r in [alice, bob, pierre]) {
      await r.ensureConnected();
    }
    for (final r in [alice, bob, pierre]) {
      await r.refreshGroups();
    }
    await _wait();
    return (alice, bob, pierre, g.id, ghostId);
  }

  test('le fantôme retiré disparaît chez moi et chez les autres, aussitôt',
      () async {
    final (alice, bob, pierre, g, ghost) = await hellfest();
    expect(names(alice, g), ['Alice', 'Bob', 'Pierre', 'Pierre']);
    expect(names(bob, g), ['Alice', 'Bob', 'Pierre', 'Pierre']);

    expect(await alice.removeMember(g, ghost), isTrue);
    expect(names(alice, g), ['Alice', 'Bob', 'Pierre']);
    await _wait(2800); // les autres relisent l'annuaire (au plus toutes les 2 s)
    expect(names(bob, g), ['Alice', 'Bob', 'Pierre']);
    expect(names(pierre, g), ['Alice', 'Bob', 'Pierre']);
    // C'est bien le vrai Pierre qui reste.
    expect(alice.members(g).map((m) => m.memberId),
        contains(pierre.identity!.memberId));
    expect(alice.members(g).map((m) => m.memberId), isNot(contains(ghost)));
    for (final r in [alice, bob, pierre]) {
      await r.dispose();
    }
  });

  test('il ne revient pas à la synchronisation suivante, ni chez un nouveau',
      () async {
    final (alice, bob, pierre, g, ghost) = await hellfest();
    await alice.removeMember(g, ghost);
    await alice.refreshGroups();
    await bob.refreshGroups();
    expect(names(alice, g), ['Alice', 'Bob', 'Pierre']);
    expect(names(bob, g), ['Alice', 'Bob', 'Pierre']);
    final dave = await user('Dave');
    await dave.joinFromInvite(alice.inviteFor(g));
    await dave.ensureConnected();
    await dave.refreshGroups();
    expect(names(dave, g), ['Alice', 'Dave', 'Bob', 'Pierre']..sort());
    for (final r in [alice, bob, pierre, dave]) {
      await r.dispose();
    }
  });

  test('retiré par erreur : le vrai membre revient tout seul', () async {
    final (alice, bob, pierre, g, _) = await hellfest();
    final real = pierre.identity!.memberId;
    expect(await alice.removeMember(g, real), isTrue);
    expect(alice.members(g).map((m) => m.memberId), isNot(contains(real)));
    await _wait(2800); // Pierre, prévenu, republie sa fiche
    await alice.refreshGroups();
    await bob.refreshGroups();
    expect(alice.members(g).map((m) => m.memberId), contains(real));
    expect(bob.members(g).map((m) => m.memberId), contains(real));
    // Et lui n'a rien perdu.
    expect(names(pierre, g).contains('Alice'), isTrue);
    expect(pierre.groups.length, 1);
    for (final r in [alice, bob, pierre]) {
      await r.dispose();
    }
  });

  test('on ne se retire pas soi-même, ni un inconnu', () async {
    final (alice, bob, pierre, g, _) = await hellfest();
    expect(await alice.removeMember(g, alice.identity!.memberId), isFalse);
    expect(await alice.removeMember(g, 'ffff'), isFalse);
    expect(await alice.removeMember('nope', idOf(alice, g, 'Bob')), isFalse);
    expect(names(alice, g).length, 4);
    for (final r in [alice, bob, pierre]) {
      await r.dispose();
    }
  });

  test('relais injoignable : rien ne change, et on le sait', () async {
    final (alice, bob, pierre, g, ghost) = await hellfest();
    await bob.dispose();
    await pierre.dispose();
    await server.close(force: true);
    expect(await alice.removeMember(g, ghost), isFalse);
    expect(names(alice, g).length, 4);
    await alice.dispose();
  });

  test('le retrait est enregistré (relu au prochain lancement)', () async {
    final store = MemoryStore();
    final alice = await RealRepository.load(store);
    await alice.createIdentity('Alice');
    alice.updateSettings(AppSettings(serverUrl: ws));
    final g = await alice.createGroup('Hellfest');
    final old = await user('Pierre');
    await old.joinFromInvite(alice.inviteFor(g.id));
    await old.ensureConnected();
    await old.refreshGroups();
    final ghost = old.identity!.memberId;
    await old.dispose();
    await alice.ensureConnected();
    await alice.refreshGroups();
    expect(names(alice, g.id), ['Alice', 'Pierre']);
    expect(await alice.removeMember(g.id, ghost), isTrue);
    await alice.dispose();
    final again = await RealRepository.load(store);
    expect(names(again, g.id), ['Alice']);
    await again.dispose();
  });
}
