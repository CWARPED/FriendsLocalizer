import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/festival_deadline.dart';

void main() {
  test('sans durée : pas d\'heure d\'arrêt, jamais expiré', () {
    expect(festivalUntil(1000, 0), isNull);
    expect(festivalExpired(null, 1 << 50), isFalse);
  });

  test('durée choisie : arrêt à maintenant + durée', () {
    expect(festivalUntil(1000, 60), 1000 + 3600000);
  });

  test('expiré dès que l\'heure d\'arrêt est atteinte', () {
    expect(festivalExpired(5000, 4999), isFalse);
    expect(festivalExpired(5000, 5000), isTrue);
    expect(festivalExpired(5000, 9000), isTrue);
  });

  test('durée libre : entre 1 h et une semaine', () {
    expect(parseFestivalHours('36'), 36);
    expect(parseFestivalHours(' 2 '), 2);
    expect(parseFestivalHours('168'), 168);
    expect(parseFestivalHours(''), isNull);
    expect(parseFestivalHours('0'), isNull);
    expect(parseFestivalHours('169'), isNull);
    expect(parseFestivalHours('1.5'), isNull);
    expect(parseFestivalHours('abc'), isNull);
  });
}
