import 'dart:ui' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/l10n.dart';
import 'package:friends_localizer/ui/models.dart';
import 'package:friends_localizer/ui/rally_notifier.dart';

RallyEvent _e({String from = 'Tom', String label = 'Tente', int ts = 1000}) =>
    RallyEvent(
        groupId: 'g1',
        groupName: 'Festival',
        fromName: from,
        label: label,
        timestampMs: ts);

void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));

  test('texte : qui appelle, où, dans quel groupe', () {
    final t = rallyNotificationText(fr, _e());
    expect(t.title, 'Tom sonne le ralliement');
    expect(t.body, 'Tente · Festival');
  });

  test('rendez-vous sans nom, émetteur inconnu : textes de repli', () {
    final t = rallyNotificationText(fr, _e(from: '', label: ''));
    expect(t.title, 'Festival sonne le ralliement');
    expect(t.body, 'Rendez-vous · Festival');
  });

  test('même ralliement = même numéro (une seule notification)', () {
    expect(rallyNotificationId('g1', 1000), rallyNotificationId('g1', 1000));
    expect(rallyNotificationId('g1', 1000),
        isNot(rallyNotificationId('g1', 2000)));
    expect(rallyNotificationId('g1', 1000),
        isNot(rallyNotificationId('g2', 1000)));
    // Valeur FIXE : l'écran et le service (deux isolates) doivent calculer
    // le même numéro, y compris après un redémarrage de l'app.
    expect(rallyNotificationId('g1', 1000), 224377450);
  });
}
