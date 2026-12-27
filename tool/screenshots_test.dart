// Captures d'écran des écrans principaux, avec de faux amis (FakeRepository).
// Sert à relire le design sans téléphone :
//   tool/fl test tool/screenshots_test.dart --update-goldens
// Les images sortent dans build/screenshots/.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/app/heading.dart';
import 'package:friends_localizer/app/sensors.dart';
import 'package:friends_localizer/ui/app_scope.dart';
import 'package:friends_localizer/ui/fake_repository.dart';
import 'package:friends_localizer/ui/models.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/screens/group_detail_screen.dart';
import 'package:friends_localizer/ui/screens/groups_screen.dart';
import 'package:friends_localizer/ui/screens/invite_screen.dart';
import 'package:friends_localizer/ui/screens/join_group_screen.dart';
import 'package:friends_localizer/ui/screens/onboarding_screen.dart';
import 'package:friends_localizer/ui/screens/radar_screen.dart';
import 'package:friends_localizer/ui/screens/settings_screen.dart';
import 'package:friends_localizer/ui/screens/tutorial_screen.dart';
import 'package:friends_localizer/ui/tutorial.dart';
import '../test/ui/festival_mode_card_test.dart' show FakeFestival;

class _Heading implements HeadingProvider {
  @override
  Stream<HeadingReading> readings() =>
      Stream.value(const HeadingReading(30, accuracyDegrees: 10));
}

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = await File('$dir/$f').readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Roboto',
      ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
}

Future<FakeRepository> _repo({bool radar = false}) async {
  final repo = FakeRepository();
  await repo.createIdentity('Marie');
  repo.updateSettings(AppSettings(
      serverUrl: 'wss://relais.example/fl',
      myLat: 48.0,
      myLon: 2.0,
      compassView: !radar));
  await repo.createGroup('Festival');
  await repo.createGroup('Coloc');
  return repo;
}

void main() {
  setUpAll(_loadFonts);

  Future<void> shot(WidgetTester tester, String name, FakeRepository repo,
      Widget screen,
      {bool dark = true, Future<void> Function()? after}) async {
    tester.view.physicalSize = const Size(824, 1784); // 412 x 892 dp
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark
            ? buildDarkTheme(fontFamily: 'Roboto')
            : buildLightTheme(fontFamily: 'Roboto'),
        home: screen,
      ),
    ));
    await tester.pumpAndSettle();
    if (after != null) {
      await after();
      await tester.pumpAndSettle();
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../build/screenshots/$name.png'));
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('onboarding', (tester) async {
    await shot(tester, '1-onboarding', FakeRepository(),
        const OnboardingScreen());
  });

  for (final dark in [true, false]) {
    final suffix = dark ? 'sombre' : 'clair';
    testWidgets('accueil $suffix', (tester) async {
      await shot(tester, '2-accueil-$suffix', await _repo(),
          const GroupsScreen(),
          dark: dark);
    });

    testWidgets('boussole $suffix', (tester) async {
      await shot(
          tester,
          '3-boussole-$suffix',
          await _repo(),
          RadarScreen(
              groupId: 'g0',
              groupName: 'Festival',
              headingProvider: _Heading()),
          dark: dark);
    });

    testWidgets('radar $suffix', (tester) async {
      await shot(
          tester,
          '3-radar-$suffix',
          await _repo(radar: true),
          RadarScreen(
              groupId: 'g0',
              groupName: 'Festival',
              headingProvider: _Heading()),
          dark: dark);
    });

    testWidgets('radar guidage $suffix', (tester) async {
      await shot(
          tester,
          '4-radar-guidage-$suffix',
          await _repo(radar: true),
          RadarScreen(
              groupId: 'g0',
              groupName: 'Festival',
              headingProvider: _Heading()),
          dark: dark,
          after: () => tester.tap(find.widgetWithText(ListTile, 'Tom')));
    });
  }

  testWidgets('accueil sans relais', (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    repo.updateSettings(const AppSettings());
    await shot(tester, '5-accueil-sans-relais', repo, const GroupsScreen());
  });

  testWidgets('invitation', (tester) async {
    await shot(tester, '6-invitation', await _repo(),
        const InviteScreen(groupId: 'g0', groupName: 'Festival'));
  });

  testWidgets('rejoindre', (tester) async {
    await shot(tester, '7-rejoindre', await _repo(), const JoinGroupScreen());
  });

  testWidgets('membres', (tester) async {
    await shot(tester, '8-membres', await _repo(),
        const GroupDetailScreen(groupId: 'g0'));
  });

  testWidgets('reglages', (tester) async {
    await shot(tester, '9-reglages', await _repo(), const SettingsScreen(),
        dark: false);
  });

  for (var i = 0; i < tutorialPages.length; i++) {
    testWidgets('tutoriel page ${i + 1}', (tester) async {
      await shot(tester, 'tuto-${i + 1}', FakeRepository(),
          TutorialScreen(onDone: () {}),
          dark: i.isEven, after: () async {
        for (var k = 0; k < i; k++) {
          await tester.tap(find.text('Suivant'));
          await tester.pumpAndSettle();
        }
      });
    });
  }

  testWidgets('accueil : mode festival avec réglages à corriger',
      (tester) async {
    await shot(
        tester,
        '2-accueil-festival-a-corriger',
        await _repo(),
        GroupsScreen(
            festivalController: FakeFestival(
                on: true, gps: false, always: false, battery: false)));
  });

  testWidgets('accueil : prêt pour le festival', (tester) async {
    await shot(tester, '2-accueil-festival-pret', await _repo(),
        GroupsScreen(festivalController: FakeFestival(on: true)));
  });
}
