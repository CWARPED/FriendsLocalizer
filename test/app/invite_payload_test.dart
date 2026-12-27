import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/app/onboarding.dart';

void main() {
  test('extractInvitePayload : lien, payload nu, espaces', () {
    expect(extractInvitePayload('fl://join#ABC'), 'ABC');
    expect(extractInvitePayload('  ABC  '), 'ABC');
    expect(extractInvitePayload('ABC'), 'ABC');
  });

  test('tryDecodeInvite : valide -> invitation, invalide -> null', () {
    final payload = GroupInvite(
      groupId: 'g1',
      groupName: 'Festival',
      groupSecret: Uint8List(32),
      creatorName: 'Marie',
      creatorSignPublicKey: Uint8List(32),
    ).encode();
    expect(tryDecodeInvite(payload)?.groupName, 'Festival');
    expect(tryDecodeInvite('fl://join#$payload')?.groupName, 'Festival');
    expect(tryDecodeInvite('pas un qr'), isNull);
  });

  group('lien cliquable (https)', () {
    // Secret et clé choisis pour produire des « + », « / » et « = » en base64.
    final payload = GroupInvite(
      groupId: 'g1',
      groupName: 'Fête ? oui > non',
      groupSecret: Uint8List.fromList(List.generate(32, (i) => 255 - i * 3)),
      creatorName: 'Zoé',
      creatorSignPublicKey: Uint8List.fromList(List.generate(32, (i) => 251)),
    ).encode();

    test('le lien partagé est une adresse https, sans caractère fragile', () {
      final link = inviteWebLink(payload);
      expect(link, startsWith('$kInvitePageUrl#'));
      expect(link, startsWith('https://'));
      final fragment = link.substring(link.indexOf('#') + 1);
      // Ni « + », « / », « = » : les messageries coupent parfois le lien là.
      expect(RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(fragment), isTrue);
    });

    test('il redonne la même invitation', () {
      final back = tryDecodeInvite(inviteWebLink(payload));
      expect(back?.groupName, 'Fête ? oui > non');
      expect(back?.creatorName, 'Zoé');
      expect(back?.groupSecret, GroupInvite.decode(payload).groupSecret);
    });

    test('la page le transforme en fl://join#… : lu pareil', () {
      final fragment = inviteWebLink(payload).split('#').last;
      expect(tryDecodeInvite('fl://join#$fragment')?.groupName,
          'Fête ? oui > non');
      // Et le dépôt rejoint le groupe à partir de ce fragment tel quel.
      expect(GroupInvite.decode(fragment).creatorName, 'Zoé');
    });

    test('l\'ancien lien fl:// reste lu', () {
      expect(extractInvitePayload(inviteLink(payload)), payload);
    });
  });
}
