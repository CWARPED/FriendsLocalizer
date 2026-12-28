import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/app.dart';
import 'package:friends_localizer/ui/app_scope.dart';
import 'package:friends_localizer/ui/fake_repository.dart';
import 'package:friends_localizer/ui/l10n.dart';

Map<String, dynamic> _arb(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

/// Variables d'un texte : `{name}`, `{count, plural, ...}` -> {name, count}.
Set<String> _placeholders(String s) =>
    RegExp(r'\{(\w+)[,}]').allMatches(s).map((m) => m.group(1)!).toSet();

void main() {
  const supported = AppLocalizations.supportedLocales;

  test('langue du téléphone si traduite, sinon anglais', () {
    Locale pick(List<Locale> phone) => resolveAppLocale(phone, supported);
    expect(pick(const [Locale('fr', 'CA')]), const Locale('fr'));
    expect(pick(const [Locale('pt', 'BR')]), const Locale('pt'));
    expect(pick(const [Locale('zh', 'TW')]), const Locale('zh'));
    // Langue non traduite : on prend la suivante dans les préférences…
    expect(pick(const [Locale('sv'), Locale('de', 'AT')]), const Locale('de'));
    // …et à défaut l'anglais.
    expect(pick(const [Locale('sv')]), const Locale('en'));
    expect(resolveAppLocale(null, supported), const Locale('en'));
  });

  test('chaque langue traduit toutes les clés, avec les mêmes variables', () {
    final fr = _arb('fr');
    for (final locale in supported) {
      final code = locale.languageCode;
      final arb = _arb(code);
      expect(_keys(arb), _keys(fr), reason: 'clés de app_$code.arb');
      for (final k in _keys(fr)) {
        expect((arb[k] as String).trim(), isNotEmpty, reason: '$code/$k');
        expect(_placeholders(arb[k] as String), _placeholders(fr[k] as String),
            reason: 'variables de $code/$k');
      }
    }
  });

  test('textes courts : boutons et libellés ne débordent pas', () {
    // Limites en caractères, valables pour toutes les langues.
    const limits = {
      'stayFindable': 24,
      'follow5min': 16,
      'refresh': 14,
      'create': 12,
      'join': 12,
      'turnOn': 12,
      'allow': 12,
      'adjust': 12,
      'fix': 12,
      'change': 12,
      'noTimeLimit': 16,
      'meetingPoint': 20,
      'meetingPointSetHere': 16,
      'meetingPointRemove': 14,
      'rally': 24,
      'install': 12,
      'removeAction': 12,
      'checkUpdate': 12,
      'rallyYes': 14,
      'rallyNo': 18,
      'themeAuto': 8,
      'themeLight': 8,
      'themeDark': 8,
      'compassN': 2,
      'compassE': 2,
      'compassS': 2,
      'compassW': 2,
    };
    for (final locale in supported) {
      final arb = _arb(locale.languageCode);
      limits.forEach((k, max) {
        expect((arb[k] as String).characters.length, lessThanOrEqualTo(max),
            reason: '${locale.languageCode}/$k = "${arb[k]}"');
      });
    }
  });

  test('le tutoriel cite le nom exact de « Rester trouvable »', () {
    for (final locale in supported) {
      final l = lookupAppLocalizations(locale);
      expect(l.tuto3Body, contains(l.stayFindable),
          reason: locale.languageCode);
    }
  });

  // Chaque langue s'affiche réellement, sur petit écran, sans débordement.
  for (final locale in supported) {
    testWidgets('accueil en ${locale.languageCode} sur petit écran',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final repo = FakeRepository();
      await repo.createIdentity('Marie');
      await repo.createGroup('Amis');
      await tester.pumpWidget(
          AppScope(repository: repo, child: const FriendsApp()));
      await tester.pumpAndSettle();
      final l = lookupAppLocalizations(locale);
      expect(find.text(l.myGroups), findsOneWidget);
      expect(find.text(l.stayFindable), findsOneWidget);
      expect(Directionality.of(tester.element(find.text(l.myGroups))),
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr);
      expect(tester.takeException(), isNull);
    });
  }
}
