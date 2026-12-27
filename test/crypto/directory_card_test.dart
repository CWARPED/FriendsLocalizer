import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/crypto/directory_card.dart';
import 'package:friends_localizer/crypto/group.dart';
import 'package:friends_localizer/crypto/identity.dart';

void main() {
  test('fiche scellée puis ouverte par un membre du groupe', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final blob = await DirectoryCard.seal(me: me, group: group, name: 'Marie');
    final card = await DirectoryCard.open(blob, group);
    expect(card!.name, 'Marie');
    expect(card.signPublicKey, me.signPublicKey);
    expect(card.left, isFalse);
  });

  test('le nom n\'apparaît pas en clair dans la fiche', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final blob =
        await DirectoryCard.seal(me: me, group: group, name: 'PrenomSecret');
    expect(String.fromCharCodes(blob).contains('PrenomSecret'), isFalse);
  });

  test('illisible avec la clé d\'un autre groupe', () async {
    final me = await Identity.generate();
    final blob = await DirectoryCard.seal(
        me: me, group: await Group.create('g1'), name: 'Marie');
    expect(await DirectoryCard.open(blob, await Group.create('g1')), isNull);
  });

  test('fiche altérée ou trop courte : rejetée', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final blob = await DirectoryCard.seal(me: me, group: group, name: 'Marie');
    final bad = Uint8List.fromList(blob)..[blob.length - 1] ^= 1;
    expect(await DirectoryCard.open(bad, group), isNull);
    expect(await DirectoryCard.open(Uint8List(5), group), isNull);
  });

  test('fiche « parti » : drapeau left', () async {
    final me = await Identity.generate();
    final group = await Group.create('g1');
    final blob = await DirectoryCard.seal(
        me: me, group: group, name: 'Marie', left: true);
    expect((await DirectoryCard.open(blob, group))!.left, isTrue);
  });

  test('clés dérivées : toutes différentes, stables, canal imprévisible', () async {
    final g = await Group.create('g1');
    final k = await g.keys();
    final again = await Group('g1', g.groupSecret, []).keys();
    expect(k.channelId, again.channelId);
    expect(k.relayToken, again.relayToken);
    expect(RegExp(r'^[0-9a-f]{32}$').hasMatch(k.channelId), isTrue);
    expect(RegExp(r'^[A-Za-z0-9_-]{20,64}$').hasMatch(k.relayToken), isTrue);
    expect(k.encryption, isNot(k.directory));
    final other = await (await Group.create('g1')).keys();
    expect(other.channelId, isNot(k.channelId));
  });
}
