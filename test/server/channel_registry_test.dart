import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/server/channel_registry.dart';

const chanA = '00112233445566778899aabbccddeeff';
const chanB = 'ffeeddccbbaa99887766554433221100';
const tokA = 'tokenAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
const tokB = 'tokenBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB';
final slot1 = 'ab' * 32;
final slot2 = 'cd' * 32;

void main() {
  test('premier jeton retenu, un autre jeton est refusé', () {
    final r = ChannelRegistry(nowMs: () => 0);
    expect(r.authorize(chanA, tokA), isTrue);
    expect(r.authorize(chanA, tokA), isTrue);
    expect(r.authorize(chanA, tokB), isFalse);
  });

  test('canal ou jeton mal formé : refusé', () {
    final r = ChannelRegistry(nowMs: () => 0);
    expect(r.authorize('g123', tokA), isFalse);
    expect(r.authorize(chanA, 'court'), isFalse);
    expect(r.authorize('${chanA}00', tokA), isFalse);
    expect(r.channelCount, 0);
  });

  test('fiches : lecture/écriture réservées au porteur du jeton', () {
    final r = ChannelRegistry(nowMs: () => 0);
    final card = Uint8List.fromList([1, 2, 3]);
    expect(r.putCard(chanA, tokA, slot1, card), isTrue);
    expect(r.cards(chanA, tokA), [card]);
    expect(r.cards(chanA, tokB), isNull);
    expect(r.putCard(chanA, tokB, slot2, card), isFalse);
    expect(r.removeCard(chanA, tokB, slot1), isFalse);
    expect(r.removeCard(chanA, tokA, slot1), isTrue);
    expect(r.cards(chanA, tokA), isEmpty);
  });

  test('bornes : taille de fiche, nombre de fiches, emplacement valide', () {
    final r = ChannelRegistry(
        nowMs: () => 0, maxCardsPerChannel: 1, maxCardBytes: 4);
    expect(r.putCard(chanA, tokA, slot1, Uint8List(5)), isFalse); // trop gros
    expect(r.putCard(chanA, tokA, 'pas-un-slot', Uint8List(2)), isFalse);
    expect(r.putCard(chanA, tokA, slot1, Uint8List(2)), isTrue);
    expect(r.putCard(chanA, tokA, slot2, Uint8List(2)), isFalse); // plein
    expect(r.putCard(chanA, tokA, slot1, Uint8List(3)), isTrue); // remplacement
  });

  test('registre plein : refuse, sauf si un canal inactif peut être évincé', () {
    var now = 0;
    final r = ChannelRegistry(
        nowMs: () => now, maxChannels: 1, idleEvictMs: 1000);
    expect(r.authorize(chanA, tokA), isTrue);
    expect(r.authorize(chanB, tokB), isFalse); // plein, A encore actif
    now = 5000;
    expect(r.authorize(chanB, tokB), isTrue); // A inactif -> évincé
    expect(r.channelCount, 1);
  });
}
