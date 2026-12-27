import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/app/update.dart';
import 'package:friends_localizer/app/version.dart';

void main() {
  test('la version écrite dans le code suit pubspec.yaml', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(line.trim(), 'version: $kAppVersion+$kAppBuild',
        reason: 'mettre à jour lib/app/version.dart avec pubspec.yaml');
  });

  const ok =
      '{"build": 12, "name": "0.3.0", "url": "https://cwarped.github.io/FriendsLocalizer/FriendsLocalizer.apk"}';

  test('version plus récente : mise à jour proposée', () {
    final u = parseUpdate(ok, currentBuild: 9)!;
    expect(u.build, 12);
    expect(u.name, '0.3.0');
    expect(u.url, endsWith('FriendsLocalizer.apk'));
  });

  test('même version ou plus ancienne : rien', () {
    expect(parseUpdate(ok, currentBuild: 12), isNull);
    expect(parseUpdate(ok, currentBuild: 30), isNull);
  });

  test('réponse illisible ou incomplète : rien, sans erreur', () {
    expect(parseUpdate('', currentBuild: 1), isNull);
    expect(parseUpdate('<html>404</html>', currentBuild: 1), isNull);
    expect(parseUpdate('{"build": "12"}', currentBuild: 1), isNull);
    expect(parseUpdate('{"build": 12, "name": "x"}', currentBuild: 1), isNull);
    expect(parseUpdate('[1,2]', currentBuild: 1), isNull);
  });

  test('l\'APK ne peut venir que de la page du projet, en https', () {
    String at(String url) => '{"build": 12, "name": "0.3.0", "url": "$url"}';
    expect(parseUpdate(at('http://cwarped.github.io/FriendsLocalizer/a.apk'),
        currentBuild: 1), isNull);
    expect(parseUpdate(at('https://evil.example/FriendsLocalizer.apk'),
        currentBuild: 1), isNull);
    expect(
        parseUpdate(at('https://cwarped.github.io.evil.example/a.apk'),
            currentBuild: 1),
        isNull);
    expect(
        parseUpdate(at('https://cwarped.github.io/AutreProjet/a.apk'),
            currentBuild: 1),
        isNull);
  });

  test('une vérification par jour au plus', () {
    const day = 24 * 3600 * 1000;
    expect(updateCheckDue(lastCheckMs: null, nowMs: 5), isTrue);
    expect(updateCheckDue(lastCheckMs: 1000, nowMs: 1000 + day - 1), isFalse);
    expect(updateCheckDue(lastCheckMs: 1000, nowMs: 1000 + day), isTrue);
    // Horloge reculée : on revérifie plutôt que d'attendre indéfiniment.
    expect(updateCheckDue(lastCheckMs: 9000, nowMs: 1000), isTrue);
  });
}
