import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/app/proximity.dart';

void main() {
  test('alerte au moment où l\'on passe sous 20 m, une seule fois', () {
    final p = ProximityTrigger();
    expect(p.update('tom', 80), isFalse);
    expect(p.update('tom', 25), isFalse);
    expect(p.update('tom', 19), isTrue);
    expect(p.update('tom', 12), isFalse);
    expect(p.update('tom', 5), isFalse);
  });

  test('le GPS qui tremble autour de 20 m ne fait pas vibrer en boucle', () {
    final p = ProximityTrigger();
    expect(p.update('tom', 30), isFalse);
    expect(p.update('tom', 18), isTrue);
    expect(p.update('tom', 23), isFalse);
    expect(p.update('tom', 19), isFalse);
    expect(p.update('tom', 28), isFalse);
    expect(p.update('tom', 17), isFalse);
  });

  test('on s\'éloigne vraiment puis on revient : nouvelle alerte', () {
    final p = ProximityTrigger();
    p.update('tom', 30);
    expect(p.update('tom', 10), isTrue);
    expect(p.update('tom', 60), isFalse);
    expect(p.update('tom', 15), isTrue);
  });

  test('déjà tout près à l\'ouverture : pas d\'alerte (on ne vient pas d\'arriver)',
      () {
    final p = ProximityTrigger();
    expect(p.update('tom', 8), isFalse);
    expect(p.update('tom', 6), isFalse);
  });

  test('changer de cible repart de zéro', () {
    final p = ProximityTrigger();
    p.update('tom', 50);
    expect(p.update('ana', 10), isFalse); // première mesure pour Ana
    expect(p.update('ana', 60), isFalse);
    expect(p.update('ana', 12), isTrue);
  });

  test('pas de cible ou distance inconnue : rien', () {
    final p = ProximityTrigger();
    expect(p.update(null, null), isFalse);
    expect(p.update('tom', null), isFalse);
    p.update('tom', 50);
    expect(p.update('tom', null), isFalse);
    expect(p.update('tom', 10), isTrue);
  });

  test('isVeryClose : sous le seuil', () {
    expect(isVeryClose(19.9), isTrue);
    expect(isVeryClose(20), isFalse);
  });
}
