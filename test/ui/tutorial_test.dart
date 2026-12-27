import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/app.dart';
import 'package:friends_localizer/ui/app_scope.dart';
import 'package:friends_localizer/ui/fake_repository.dart';
import 'package:friends_localizer/ui/l10n.dart';
import 'package:friends_localizer/ui/models.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/tutorial.dart';
import 'package:friends_localizer/ui/screens/groups_screen.dart';
import 'package:friends_localizer/ui/screens/settings_screen.dart';
import 'package:friends_localizer/ui/screens/tutorial_screen.dart';

void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));

  test('le tutoriel reste court : 3 à 5 pages, textes brefs (toutes langues)',
      () {
    expect(tutorialPages.length, inInclusiveRange(3, 5));
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final page in tutorialPages) {
        final where = '$locale : ${page.title(l)}';
        expect(page.title(l).length, lessThanOrEqualTo(28), reason: where);
        expect(page.body(l).length, lessThanOrEqualTo(170), reason: where);
      }
    }
  });

  // Garde-fou : chaque page tient sur un petit téléphone, dans les deux thèmes,
  // sans débordement (une erreur de mise en page fait échouer le test).
  for (final dark in [true, false]) {
    testWidgets('chaque page tient sur un petit écran (${dark ? 'sombre' : 'clair'})',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: dark ? buildDarkTheme() : buildLightTheme(),
        home: TutorialScreen(onDone: () {}),
      ));
      await tester.pumpAndSettle();
      for (var i = 0; i < tutorialPages.length; i++) {
        expect(find.text(tutorialPages[i].title(fr)), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (i < tutorialPages.length - 1) {
          await tester.tap(find.text('Suivant'));
          await tester.pumpAndSettle();
        }
      }
      expect(find.text('C\'est parti'), findsOneWidget);
      expect(find.text('Passer').hitTestable(), findsNothing);
    });
  }

  testWidgets('« Passer » et « C\'est parti » terminent le tutoriel',
      (tester) async {
    var done = 0;
    await tester.pumpWidget(MaterialApp(
        theme: buildDarkTheme(), home: TutorialScreen(onDone: () => done++)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Passer'));
    expect(done, 1);
    for (var i = 0; i < tutorialPages.length - 1; i++) {
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('C\'est parti'));
    expect(done, 2);
  });

  testWidgets('premier lancement : prénom, puis tutoriel, puis accueil',
      (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final repo = FakeRepository();
    repo.updateSettings(const AppSettings(serverUrl: 'ws://x')); // jamais vu
    await tester.pumpWidget(
        AppScope(repository: repo, child: const FriendsApp()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Marie');
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    expect(find.byType(TutorialScreen), findsOneWidget);
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupsScreen), findsOneWidget);
    expect(repo.settings.tutorialSeen, kTutorialVersion);
  });

  testWidgets('déjà vu : on arrive directement à l\'accueil', (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    await tester.pumpWidget(
        AppScope(repository: repo, child: const FriendsApp()));
    await tester.pumpAndSettle();
    expect(find.byType(TutorialScreen), findsNothing);
    expect(find.byType(GroupsScreen), findsOneWidget);
  });

  testWidgets('réglages : « Revoir le tutoriel » le rouvre', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(theme: buildDarkTheme(), home: const SettingsScreen()),
    ));
    await tester.tap(find.text('Revoir le tutoriel'));
    await tester.pumpAndSettle();
    expect(find.byType(TutorialScreen), findsOneWidget);
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(TutorialScreen), findsNothing);
  });
}
