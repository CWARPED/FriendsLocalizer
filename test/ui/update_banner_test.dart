import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/app/update.dart';
import 'package:friends_localizer/ui/app_scope.dart';
import 'package:friends_localizer/ui/fake_repository.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/update_source.dart';
import 'package:friends_localizer/ui/screens/groups_screen.dart';
import 'package:friends_localizer/ui/screens/settings_screen.dart';

/// Source de mises à jour simulée.
class FakeUpdates implements UpdateSource {
  UpdateInfo? info;
  final List<String> calls = [];
  FakeUpdates(this.info);

  /// Vrai : la vérification demandée échoue (pas de réseau).
  bool offline = false;

  @override
  Future<UpdateInfo?> available({bool force = false}) async {
    calls.add(force ? 'check now' : 'check');
    if (force && offline) throw Exception('hors ligne');
    return info;
  }

  @override
  Future<void> install(UpdateInfo update) async =>
      calls.add('install ${update.build}');

  @override
  Future<void> dismiss(UpdateInfo update) async {
    calls.add('dismiss ${update.build}');
    info = null;
  }
}

const _update = UpdateInfo(
    build: 12,
    name: '0.3.0',
    url: 'https://cwarped.github.io/FriendsLocalizer/FriendsLocalizer.apk');

Future<void> _home(WidgetTester tester, FakeUpdates? updates) async {
  final repo = FakeRepository();
  await repo.createIdentity('Marie');
  await tester.pumpWidget(AppScope(
    repository: repo,
    child: MaterialApp(
        theme: buildDarkTheme(), home: GroupsScreen(updates: updates)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pas de mise à jour : pas de bandeau', (tester) async {
    await _home(tester, FakeUpdates(null));
    expect(find.textContaining('disponible'), findsNothing);
    expect(find.text('Installer'), findsNothing);
  });

  testWidgets('mise à jour : bandeau sur l\'accueil avec « Installer »',
      (tester) async {
    final updates = FakeUpdates(_update);
    await _home(tester, updates);
    expect(find.text('Version 0.3.0 disponible'), findsOneWidget);
    await tester.tap(find.text('Installer'));
    await tester.pumpAndSettle();
    expect(updates.calls, ['check', 'install 12']);
  });

  testWidgets('« Plus tard » : le bandeau disparaît pour cette version',
      (tester) async {
    final updates = FakeUpdates(_update);
    await _home(tester, updates);
    await tester.tap(find.byTooltip('Plus tard'));
    await tester.pumpAndSettle();
    expect(updates.calls, ['check', 'dismiss 12']);
    expect(find.text('Version 0.3.0 disponible'), findsNothing);
  });

  testWidgets('petit écran : le bandeau tient', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await _home(tester, FakeUpdates(_update));
    expect(tester.takeException(), isNull);
  });

  Future<void> settings(WidgetTester tester, FakeUpdates? updates) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
          theme: buildDarkTheme(), home: SettingsScreen(updates: updates)),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('Version '), 200,
        scrollable: find.byType(Scrollable).first);
  }

  testWidgets('réglages : la version installée est affichée', (tester) async {
    await settings(tester, null);
    expect(find.textContaining('Version '), findsOneWidget);
    expect(find.text('Vérifier'), findsNothing); // rien à vérifier ici
  });

  testWidgets('réglages : « Vérifier » sans nouveauté dit que l\'app est à jour',
      (tester) async {
    final updates = FakeUpdates(null);
    await settings(tester, updates);
    await tester.tap(find.text('Vérifier'));
    await tester.pumpAndSettle();
    expect(updates.calls, ['check now']);
    expect(find.text('Tu as la dernière version'), findsOneWidget);
  });

  testWidgets('réglages : « Vérifier » avec une mise à jour propose de l\'installer',
      (tester) async {
    final updates = FakeUpdates(_update);
    await settings(tester, updates);
    await tester.tap(find.text('Vérifier'));
    await tester.pumpAndSettle();
    expect(find.text('Version 0.3.0 disponible'), findsOneWidget);
    await tester.tap(find.text('Installer'));
    await tester.pumpAndSettle();
    expect(updates.calls, ['check now', 'install 12']);
  });

  testWidgets('réglages : « Vérifier » hors ligne le dit', (tester) async {
    final updates = FakeUpdates(_update)..offline = true;
    await settings(tester, updates);
    await tester.tap(find.text('Vérifier'));
    await tester.pumpAndSettle();
    expect(find.text('Hors ligne'), findsOneWidget);
    expect(find.text('Installer'), findsNothing);
  });
}
