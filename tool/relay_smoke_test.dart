// Essai de bout en bout contre un VRAI relais : deux téléphones simulés créent
// un groupe, se voient dans l'annuaire et se localisent.
//   tool/fl test tool/relay_smoke_test.dart --dart-define=RELAY=wss://cwarp.fr/fl
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/models.dart';
import 'package:friends_localizer/ui/real_repository.dart';
import 'package:friends_localizer/ui/store.dart';

const relay = String.fromEnvironment('RELAY');

void main() {
  test('deux appareils se localisent via $relay', () async {
    final alice = await RealRepository.load(MemoryStore());
    await alice.createIdentity('Alice (essai)');
    alice.updateSettings(
        const AppSettings(serverUrl: relay, myLat: 48.0, myLon: 2.0));
    final g = await alice.createGroup('Essai relais');

    // Bob n'a aucun relais configuré : il le reçoit par l'invitation.
    final bob = await RealRepository.load(MemoryStore());
    await bob.createIdentity('Bob (essai)');
    bob.updateSettings(const AppSettings(myLat: 10.0, myLon: 20.0));
    await bob.joinFromInvite(alice.inviteFor(g.id));
    expect(bob.settings.serverUrl, relay);

    await alice.ensureConnected();
    await bob.ensureConnected();
    await bob.refreshGroups();
    await alice.refreshGroups();
    expect(alice.relayStatus, RelayStatus.connected);
    expect(bob.relayStatus, RelayStatus.connected);
    expect(alice.members(g.id).map((m) => m.name), contains('Bob (essai)'));

    final bobId = bob.identity!.memberId;
    await alice.requestLocation(groupId: g.id, targetId: bobId);
    await Future<void>.delayed(const Duration(seconds: 3));
    final pos = alice.located(bobId);
    expect(pos, isNotNull);
    expect(pos!.point.latitude, closeTo(10.0, 1e-9));

    // Ménage : les deux quittent (retire leurs fiches « présent »).
    await bob.leaveGroup(g.id);
    await alice.leaveGroup(g.id);
    await Future<void>.delayed(const Duration(seconds: 1));
    await alice.dispose();
    await bob.dispose();
  }, skip: relay.isEmpty ? 'passer --dart-define=RELAY=wss://…' : false);
}
