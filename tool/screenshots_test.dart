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
import 'package:friends_localizer/app/geo.dart';
import 'package:friends_localizer/app/radar.dart';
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
import 'package:friends_localizer/ui/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../test/ui/festival_mode_card_test.dart' show FakeFestival;
import '../test/ui/location_alert_test.dart' show FakeLocationAccess;
import '../test/ui/update_banner_test.dart' show FakeUpdates;
import 'package:friends_localizer/app/update.dart';
import 'package:friends_localizer/ui/widgets/location_alert.dart';
import 'package:friends_localizer/ui/widgets/compass_view.dart';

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

  // Polices pour les captures en japonais / chinois / arabe : copiées depuis
  // l'hôte dans build/fonts (voir tool/fl shots-fonts). Absentes = carrés.
  for (final e in {
    'NotoCJK': 'build/fonts/NotoSansCJK-Regular.ttc',
    'NotoArabic': 'build/fonts/NotoSansArabic.ttf',
  }.entries) {
    final file = File(e.value);
    if (!file.existsSync()) continue;
    final loader = FontLoader(e.key)
      ..addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
    await loader.load();
  }
}

String _fontFor(Locale locale) => switch (locale.languageCode) {
      'ja' || 'zh' => 'NotoCJK',
      'ar' => 'NotoArabic',
      _ => 'Roboto',
    };

Future<FakeRepository> _repo(
    {bool radar = false, String secondGroup = 'Coloc'}) async {
  final repo = FakeRepository();
  await repo.createIdentity('Marie');
  repo.updateSettings(AppSettings(
      serverUrl: 'wss://relais.example/fl',
      myLat: 48.0,
      myLon: 2.0,
      compassView: !radar));
  await repo.createGroup('Festival');
  await repo.createGroup(secondGroup);
  return repo;
}

void main() {
  setUpAll(_loadFonts);

  Future<void> shot(WidgetTester tester, String name, FakeRepository repo,
      Widget screen,
      {bool dark = true,
      Locale locale = const Locale('fr'),
      Future<void> Function()? after}) async {
    final font = _fontFor(locale);
    tester.view.physicalSize = const Size(824, 1784); // 412 x 892 dp
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: dark
            ? buildDarkTheme(fontFamily: font)
            : buildLightTheme(fontFamily: font),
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

  testWidgets('boussole : rendez-vous visé', (tester) async {
    final repo = await _repo();
    repo.fakeMeetingPoint(
        'g0', const MeetingSpot(GeoPoint(48.0006, 1.9992), 'Tente', 'Tom', 0));
    await shot(
        tester,
        '3-boussole-rendez-vous',
        repo,
        RadarScreen(
            groupId: 'g0', groupName: 'Festival', headingProvider: _Heading()),
        after: () => tester.tap(find.widgetWithText(ListTile, 'Tente')));
  });

  testWidgets('boussole : feuille du rendez-vous', (tester) async {
    final repo = await _repo();
    repo.fakeMeetingPoint(
        'g0', const MeetingSpot(GeoPoint(48.0006, 1.9992), 'Tente', 'Tom', 0));
    await shot(
        tester,
        '3-boussole-rendez-vous-feuille',
        repo,
        RadarScreen(
            groupId: 'g0', groupName: 'Festival', headingProvider: _Heading()),
        dark: false,
        after: () => tester.tap(find.byTooltip('Rendez-vous')));
  });

  testWidgets('boussole : ralliement reçu', (tester) async {
    final repo = await _repo();
    repo.fakeMeetingPoint(
        'g0', const MeetingSpot(GeoPoint(48.0006, 1.9992), 'Tente', 'Tom', 0));
    repo.fakeRally(
        'g0',
        RallyStatus(
            callerName: 'Tom',
            label: 'Tente',
            timestampMs: DateTime.now().millisecondsSinceEpoch,
            mine: false,
            myAnswer: true,
            coming: const ['Anaïs'],
            notComing: const ['Léo']));
    await shot(
        tester,
        '3-boussole-ralliement',
        repo,
        RadarScreen(
            groupId: 'g0',
            groupName: 'Festival',
            headingProvider: _Heading(),
            initialTargetId: kPlaceTargetId));
  });

  testWidgets('boussole : tout près du rendez-vous', (tester) async {
    final repo = await _repo();
    repo.fakeMeetingPoint(
        'g0', const MeetingSpot(GeoPoint(48.0001, 2.0), 'Tente', 'Tom', 0));
    await shot(
        tester,
        '3-boussole-tout-pres',
        repo,
        RadarScreen(
            groupId: 'g0',
            groupName: 'Festival',
            headingProvider: _Heading(),
            initialTargetId: kPlaceTargetId,
            onNear: () {}));
  });

  testWidgets('boussole : position ancienne', (tester) async {
    await shot(
        tester,
        '3-boussole-position-ancienne',
        FakeRepository(),
        const Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CompassView(
                    headingDegrees: 30,
                    guidedId: 'tom00',
                    targets: [
                      RadarTarget(
                          memberId: 'tom00',
                          name: 'Tom',
                          angleDegrees: 60,
                          radiusFraction: 0.7,
                          distanceMeters: 240,
                          freshnessSeconds: 540),
                      RadarTarget(
                          memberId: 'ana00',
                          name: 'Anaïs',
                          angleDegrees: 200,
                          radiusFraction: 0.8,
                          distanceMeters: 310,
                          freshnessSeconds: 8),
                    ]),
              ),
            ),
          ),
        ));
  });

  testWidgets('boussole : ralliement que j\'ai sonné', (tester) async {
    final repo = await _repo();
    repo.fakeMeetingPoint(
        'g0', const MeetingSpot(GeoPoint(48.0006, 1.9992), 'Tente', 'Marie', 0));
    repo.fakeRally(
        'g0',
        RallyStatus(
            callerName: 'Marie',
            label: 'Tente',
            timestampMs: DateTime.now().millisecondsSinceEpoch,
            mine: true,
            coming: const ['Anaïs', 'Tom'],
            notComing: const ['Léo']));
    await shot(
        tester,
        '3-boussole-ralliement-sonne',
        repo,
        RadarScreen(
            groupId: 'g0', groupName: 'Festival', headingProvider: _Heading()),
        dark: false);
  });

  testWidgets('accueil : durée libre', (tester) async {
    await shot(tester, '2-accueil-duree-libre', await _repo(),
        GroupsScreen(festivalController: FakeFestival(on: true)),
        after: () async {
      await tester.tap(find.text('Changer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Autre…'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '36');
    });
  });

  testWidgets('reglages : version et vérification', (tester) async {
    await shot(tester, '9-reglages-version', await _repo(),
        SettingsScreen(updates: FakeUpdates(null)), after: () async {
      await tester.scrollUntilVisible(find.text('Vérifier'), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Vérifier'));
    });
  });

  testWidgets('radar : rendez-vous', (tester) async {
    final repo = await _repo(radar: true);
    repo.fakeMeetingPoint(
        'g0', const MeetingSpot(GeoPoint(48.0006, 1.9992), '', 'Tom', 0));
    await shot(
        tester,
        '3-radar-rendez-vous',
        repo,
        RadarScreen(
            groupId: 'g0', groupName: 'Festival', headingProvider: _Heading()));
  });

  testWidgets('accueil : mise à jour disponible', (tester) async {
    await shot(
        tester,
        '2-accueil-mise-a-jour',
        await _repo(),
        GroupsScreen(
            updates: FakeUpdates(const UpdateInfo(
                build: 99,
                name: '0.3.0',
                url:
                    'https://cwarped.github.io/FriendsLocalizer/FriendsLocalizer.apk'))));
  });

  testWidgets('accueil : durée limitée', (tester) async {
    await shot(
        tester,
        '2-accueil-duree',
        await _repo(),
        GroupsScreen(
            festivalController: FakeFestival(
                on: true,
                minutes: 240,
                untilMs: DateTime(2026, 7, 4, 3, 15).millisecondsSinceEpoch)));
  });

  testWidgets('accueil : choix de la durée', (tester) async {
    await shot(tester, '2-accueil-duree-choix', await _repo(),
        GroupsScreen(festivalController: FakeFestival(on: true)),
        after: () => tester.tap(find.text('Changer')));
  });

  testWidgets('boussole : localisation refusée', (tester) async {
    await shot(
        tester,
        '3-boussole-localisation-refusee',
        await _repo(),
        RadarScreen(
            groupId: 'g0',
            groupName: 'Amis',
            headingProvider: _Heading(),
            locationAccess: FakeLocationAccess(LocationProblem.denied)));
  });

  // Captures anglaises de README.en.md (docs/images/en/).
  testWidgets('README anglais', (tester) async {
    const en = Locale('en');
    Future<FakeRepository> repo() => _repo(secondGroup: 'Flatmates');
    RadarScreen compass() => RadarScreen(
        groupId: 'g0', groupName: 'Festival', headingProvider: _Heading());
    await shot(tester, 'readme-en-home', await repo(),
        GroupsScreen(festivalController: FakeFestival(on: true)),
        locale: en);
    await shot(tester, 'readme-en-compass', await repo(), compass(),
        locale: en);
    final withPlace = await repo();
    withPlace.fakeMeetingPoint('g0',
        const MeetingSpot(GeoPoint(48.0006, 1.9992), 'Tent', 'Tom', 0));
    await shot(tester, 'readme-en-meeting-point', withPlace, compass(),
        locale: en,
        after: () => tester.tap(find.widgetWithText(ListTile, 'Tent')));
    await shot(tester, 'readme-en-invite', await repo(),
        const InviteScreen(groupId: 'g0', groupName: 'Festival'),
        locale: en);
  });

  // Une planche par langue : accueil, boussole, tutoriel « Rester trouvable ».
  for (final locale in AppLocalizations.supportedLocales) {
    final code = locale.languageCode;
    testWidgets('langue $code', (tester) async {
      await shot(
          tester,
          'lang-$code-1-accueil',
          await _repo(),
          GroupsScreen(
              festivalController:
                  FakeFestival(on: true, gps: false, battery: false)),
          locale: locale);
      await shot(
          tester,
          'lang-$code-2-boussole',
          await _repo(),
          RadarScreen(
              groupId: 'g0',
              groupName: 'Festival',
              headingProvider: _Heading()),
          locale: locale);
      await shot(tester, 'lang-$code-3-tuto', FakeRepository(),
          TutorialScreen(onDone: () {}),
          locale: locale, after: () async {
        final l = lookupAppLocalizations(locale);
        for (var k = 0; k < 2; k++) {
          await tester.tap(find.text(l.next));
          await tester.pumpAndSettle();
        }
      });
      await shot(tester, 'lang-$code-4-reglages', await _repo(),
          const SettingsScreen(),
          locale: locale);
    });
  }
}
