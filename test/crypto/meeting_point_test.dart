import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/crypto/directory_card.dart';
import 'package:friends_localizer/crypto/group.dart';
import 'package:friends_localizer/crypto/identity.dart';
import 'package:friends_localizer/crypto/meeting_point.dart';

void main() {
  Future<Uint8List> seal(Identity me, Group group,
          {String label = 'Tente', bool cleared = false, int ts = 1000}) =>
      MeetingPoint.seal(
          me: me,
          group: group,
          latitude: 48.8566,
          longitude: 2.3522,
          label: label,
          timestampMs: ts,
          cleared: cleared);

  test('rendez-vous scellé puis ouvert par un membre du groupe', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final mp = await MeetingPoint.open(await seal(me, group), group);
    expect(mp!.latitude, 48.8566);
    expect(mp.longitude, 2.3522);
    expect(mp.label, 'Tente');
    expect(mp.timestampMs, 1000);
    expect(mp.cleared, isFalse);
    expect(mp.signPublicKey, me.signPublicKey);
  });

  test('ni le nom ni la position n\'apparaissent en clair', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final text =
        String.fromCharCodes(await seal(me, group, label: 'NomSecret'));
    expect(text.contains('NomSecret'), isFalse);
    expect(text.contains('48.8566'), isFalse);
  });

  test('illisible avec la clé d\'un autre groupe', () async {
    final me = await Identity.generate();
    final blob = await seal(me, await Group.create('g1'));
    expect(await MeetingPoint.open(blob, await Group.create('g1')), isNull);
  });

  test('altéré ou trop court : rejeté', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final blob = await seal(me, group);
    final bad = Uint8List.fromList(blob)..[blob.length - 1] ^= 1;
    expect(await MeetingPoint.open(bad, group), isNull);
    expect(await MeetingPoint.open(Uint8List(5), group), isNull);
  });

  test('rendez-vous retiré : drapeau cleared', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final mp =
        await MeetingPoint.open(await seal(me, group, cleared: true), group);
    expect(mp!.cleared, isTrue);
  });

  test('nom trop long : coupé à 24 caractères', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final mp = await MeetingPoint.open(
        await seal(me, group, label: 'x' * 80), group);
    expect(mp!.label.length, kMeetingLabelMax);
  });

  test('une fiche d\'annuaire n\'est pas un rendez-vous, et inversement',
      () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final card = await DirectoryCard.seal(me: me, group: group, name: 'Marie');
    expect(await MeetingPoint.open(card, group), isNull);
    expect(await DirectoryCard.open(await seal(me, group), group), isNull);
  });

  test('emplacement du rendez-vous : stable, propre au groupe, au format du relais',
      () async {
    final g = await Group.create('g1');
    final k = await g.keys();
    expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(k.meetingSlot), isTrue);
    expect((await Group('g1', g.groupSecret, []).keys()).meetingSlot,
        k.meetingSlot);
    expect((await (await Group.create('g1')).keys()).meetingSlot,
        isNot(k.meetingSlot));
  });
}
