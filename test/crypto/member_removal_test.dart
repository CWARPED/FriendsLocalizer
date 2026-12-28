import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/crypto/directory_card.dart';
import 'package:friends_localizer/crypto/group.dart';
import 'package:friends_localizer/crypto/identity.dart';
import 'package:friends_localizer/crypto/meeting_point.dart';
import 'package:friends_localizer/crypto/member_removal.dart';

void main() {
  test('avis de retrait scellé puis ouvert par un membre du groupe', () async {
    final me = await Identity.generate();
    final ghost = await Identity.generate();
    final group = await Group.create('g1');
    final blob = await MemberRemoval.seal(
        me: me, group: group, target: ghost.signPublicKey);
    final rm = await MemberRemoval.open(blob, group);
    expect(rm!.target, ghost.signPublicKey);
    expect(rm.by, me.signPublicKey);
    expect(blob.length, lessThanOrEqualTo(1024)); // limite du relais
  });

  test('illisible avec la clé d\'un autre groupe', () async {
    final me = await Identity.generate();
    final blob = await MemberRemoval.seal(
        me: me, group: await Group.create('g1'), target: me.signPublicKey);
    expect(await MemberRemoval.open(blob, await Group.create('g1')), isNull);
  });

  test('un octet modifié : refusé', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final blob = await MemberRemoval.seal(
        me: me, group: group, target: me.signPublicKey);
    final bad = Uint8List.fromList(blob)..[blob.length - 3] ^= 1;
    expect(await MemberRemoval.open(bad, group), isNull);
  });

  test('ne se confond ni avec une fiche ni avec un rendez-vous', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final rm = await MemberRemoval.seal(
        me: me, group: group, target: me.signPublicKey);
    expect(await DirectoryCard.open(rm, group), isNull);
    expect(await MeetingPoint.open(rm, group), isNull);
    final card = await DirectoryCard.seal(me: me, group: group, name: 'Tom');
    expect(await MemberRemoval.open(card, group), isNull);
  });
}
