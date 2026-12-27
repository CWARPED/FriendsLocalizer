import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/app/heading.dart';
import 'package:friends_localizer/app/heading_providers.dart';
import 'package:friends_localizer/app/radar.dart';
import 'package:friends_localizer/app/sensors.dart';
import 'package:friends_localizer/app/geo.dart';
import 'package:friends_localizer/ui/app_scope.dart';
import 'package:friends_localizer/ui/fake_repository.dart';
import 'package:friends_localizer/ui/models.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/screens/group_detail_screen.dart';
import 'package:friends_localizer/ui/screens/radar_screen.dart';
import 'package:friends_localizer/ui/widgets/compass_view.dart';
import 'package:friends_localizer/ui/widgets/radar_view.dart';

class _LowHeading implements HeadingProvider {
  @override
  Stream<HeadingReading> readings() =>
      Stream.value(const HeadingReading(0, accuracyDegrees: 45));
}

class _UnknownHeading implements HeadingProvider {
  @override
  Stream<HeadingReading> readings() => Stream.value(const HeadingReading(123));
}

Future<FakeRepository> _repoWithGroup() async {
  final repo = FakeRepository();
  await repo.createIdentity('Marie');
  await repo.createGroup('Festival'); // id g0, membres Marie+tom00+ana00
  return repo;
}

Future<void> _open(WidgetTester tester, FakeRepository repo,
    {HeadingProvider heading = const NullHeadingProvider(),
    bool radar = false}) async {
  if (radar) {
    repo.updateSettings(repo.settings.copyWith(compassView: false));
  }
  await tester.pumpWidget(AppScope(
    repository: repo,
    child: MaterialApp(
        theme: buildDarkTheme(),
        home: RadarScreen(
            groupId: 'g0', groupName: 'Festival', headingProvider: heading)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sans boussole -> note "indisponible"', (tester) async {
    await _open(tester, await _repoWithGroup());
    expect(find.textContaining('Boussole indisponible'), findsOneWidget);
  });

  testWidgets('boussole peu fiable -> note calibration', (tester) async {
    await _open(tester, await _repoWithGroup(), heading: _LowHeading());
    expect(find.textContaining('calibre'), findsOneWidget);
  });

  testWidgets('boussole non calibrée (unknown) -> note calibration',
      (tester) async {
    await _open(tester, await _repoWithGroup(), heading: _UnknownHeading());
    expect(find.textContaining('calibre'), findsOneWidget);
  });

  testWidgets('dès l\'ouverture, la demande part et les amis apparaissent',
      (tester) async {
    final repo = await _repoWithGroup();
    await _open(tester, repo);
    expect(repo.requestCount, 1);
    // Boussole par défaut : Tom (le plus proche) au centre + ligne de la liste.
    expect(find.byType(CompassView), findsOneWidget);
    expect(find.byType(RadarView), findsNothing);
    expect(find.textContaining('Tom · '), findsOneWidget);
  });

  testWidgets('boussole : toucher un autre ami dans la liste le vise',
      (tester) async {
    await _open(tester, await _repoWithGroup());
    expect(find.textContaining('Anaïs · '), findsNothing);
    await tester.tap(find.widgetWithText(ListTile, 'Anaïs'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Anaïs · '), findsOneWidget);
    expect(find.textContaining('Tom · '), findsNothing);
  });

  testWidgets('boussole : décocher l\'ami visé passe au suivant',
      (tester) async {
    await _open(tester, await _repoWithGroup());
    await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'Tom'),
        matching: find.byType(Checkbox)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tom · '), findsNothing);
    expect(find.textContaining('Anaïs · '), findsOneWidget);
  });

  testWidgets('bascule boussole <-> radar, choix mémorisé', (tester) async {
    final repo = await _repoWithGroup();
    await _open(tester, repo);
    await tester.tap(find.byTooltip('Vue radar'));
    await tester.pumpAndSettle();
    expect(find.byType(RadarView), findsOneWidget);
    expect(repo.settings.compassView, isFalse);
    await tester.tap(find.byTooltip('Vue boussole'));
    await tester.pumpAndSettle();
    expect(find.byType(CompassView), findsOneWidget);
    expect(repo.settings.compassView, isTrue);
  });

  testWidgets('Actualiser renvoie une demande', (tester) async {
    final repo = await _repoWithGroup();
    await _open(tester, repo);
    await tester.tap(find.text('Actualiser'));
    await tester.pumpAndSettle();
    expect(repo.requestCount, 2);
  });

  testWidgets('décocher un ami retire son point du radar', (tester) async {
    await _open(tester, await _repoWithGroup(), radar: true);
    expect(find.textContaining('Tom'), findsNWidgets(2));
    await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'Tom'),
        matching: find.byType(Checkbox)));
    await tester.pumpAndSettle();
    // Plus que la ligne de liste (le point du radar a disparu).
    expect(find.textContaining('Tom'), findsOneWidget);
  });

  testWidgets('radar : toucher un ami affiche le guidage (flèche + distance)',
      (tester) async {
    await _open(tester, await _repoWithGroup(), radar: true);
    expect(find.byIcon(Icons.navigation), findsNothing);
    await tester.tap(find.widgetWithText(ListTile, 'Tom'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.navigation), findsOneWidget);
    expect(find.textContaining('Tom · à l\'instant'), findsOneWidget);
    await tester.tap(find.byTooltip('Arrêter le guidage'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.navigation), findsNothing);
  });

  testWidgets('Suivre 5 min affiche un décompte puis s\'arrête', (tester) async {
    await _open(tester, await _repoWithGroup());
    await tester.tap(find.text('Suivre 5 min'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('Arrêter 5:00'), findsOneWidget);
    await tester.tap(find.textContaining('Arrêter'));
    await tester.pump();
    expect(find.text('Suivre 5 min'), findsOneWidget);
    // Démonte l'écran pour annuler le Timer périodique (évite "pending timer").
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('on ne se voit pas soi-même', (tester) async {
    await _open(tester, await _repoWithGroup()); // identité = Marie
    expect(find.text('Marie'), findsNothing); // soi-même exclu
    expect(find.text('Tom'), findsWidgets);
  });

  testWidgets('hors ligne : alerte visible sur le radar', (tester) async {
    final repo = await _repoWithGroup();
    repo.fakeRelayStatus = RelayStatus.offline;
    await _open(tester, repo);
    expect(find.textContaining('injoignable'), findsOneWidget);
    expect(find.text('Hors ligne'), findsOneWidget);
  });

  testWidgets('le bouton Membres ouvre le détail du groupe', (tester) async {
    await _open(tester, await _repoWithGroup());
    await tester.tap(find.byTooltip('Membres'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupDetailScreen), findsOneWidget);
  });

  testWidgets('position ancienne : signalée sous la boussole', (tester) async {
    Future<void> show(int age) async {
      await tester.pumpWidget(MaterialApp(
        theme: buildDarkTheme(),
        home: Scaffold(
          body: CompassView(guidedId: 'tom', targets: [
            RadarTarget(
                memberId: 'tom',
                name: 'Tom',
                angleDegrees: 0,
                radiusFraction: 0.5,
                distanceMeters: 100,
                freshnessSeconds: age),
          ]),
        ),
      ));
      await tester.pumpAndSettle();
    }

    await show(5);
    expect(find.byIcon(Icons.history), findsNothing);
    await show(600);
    expect(find.byIcon(Icons.history), findsOneWidget);
    expect(find.textContaining('Tom · il y a 10 min'), findsOneWidget);
  });

  group('rendez-vous', () {
    MeetingSpot spot(FakeRepository repo, {String label = 'Tente'}) =>
        MeetingSpot(
            GeoPoint(repo.myPosition.latitude + 0.0005,
                repo.myPosition.longitude),
            label,
            'Tom',
            0);

    testWidgets('le drapeau ouvre la feuille ; « Poser ici » le crée',
        (tester) async {
      final repo = await _repoWithGroup();
      await _open(tester, repo);
      expect(find.widgetWithText(ListTile, 'Rendez-vous'), findsNothing);
      await tester.tap(find.byTooltip('Rendez-vous'));
      await tester.pumpAndSettle();
      expect(find.text('Supprimer'), findsNothing); // rien à retirer
      await tester.tap(find.text('Poser ici'));
      await tester.pumpAndSettle();
      expect(repo.meetingPoint('g0'), isNotNull);
      expect(find.text('Poser ici'), findsNothing); // feuille refermée
      expect(find.widgetWithText(ListTile, 'Rendez-vous'), findsOneWidget);
    });

    testWidgets('avec un nom : il s\'affiche dans la liste', (tester) async {
      final repo = await _repoWithGroup();
      await _open(tester, repo);
      await tester.tap(find.byTooltip('Rendez-vous'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Tente');
      await tester.tap(find.text('Poser ici'));
      await tester.pumpAndSettle();
      expect(repo.meetingPoint('g0')!.label, 'Tente');
      expect(find.widgetWithText(ListTile, 'Tente'), findsOneWidget);
    });

    testWidgets('la flèche reste sur un ami tant qu\'on ne le choisit pas',
        (tester) async {
      final repo = await _repoWithGroup();
      repo.fakeMeetingPoint('g0', spot(repo)); // plus près que Tom
      await _open(tester, repo);
      expect(find.textContaining('Tom · '), findsOneWidget);
      expect(find.textContaining('posé par Tom'), findsOneWidget); // liste
    });

    testWidgets('toucher sa ligne : la boussole y pointe', (tester) async {
      final repo = await _repoWithGroup();
      repo.fakeMeetingPoint('g0', spot(repo));
      await _open(tester, repo);
      await tester.tap(find.widgetWithText(ListTile, 'Tente'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tom · '), findsNothing);
      expect(find.text('56 m'), findsOneWidget); // distance sous la boussole
      expect(find.byKey(const ValueKey('guided-place')), findsOneWidget);
    });

    testWidgets('vue radar : toucher sa ligne affiche le guidage',
        (tester) async {
      final repo = await _repoWithGroup();
      repo.fakeMeetingPoint('g0', spot(repo));
      await _open(tester, repo, radar: true);
      await tester.tap(find.widgetWithText(ListTile, 'Tente'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.navigation), findsOneWidget);
      expect(find.text('56 m'), findsWidgets);
    });

    testWidgets('« Supprimer » le retire', (tester) async {
      final repo = await _repoWithGroup();
      repo.fakeMeetingPoint('g0', spot(repo));
      await _open(tester, repo);
      await tester.tap(find.byTooltip('Rendez-vous'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(repo.meetingPoint('g0'), isNull);
      expect(find.widgetWithText(ListTile, 'Tente'), findsNothing);
    });

    testWidgets('position inconnue : rien n\'est posé, et on le dit',
        (tester) async {
      final repo = await _repoWithGroup()
        ..fakeHasPosition = false;
      await _open(tester, repo);
      await tester.tap(find.byTooltip('Rendez-vous'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Poser ici'));
      await tester.pumpAndSettle();
      expect(repo.meetingPoint('g0'), isNull);
      expect(find.text('Position indisponible'), findsOneWidget);
    });
  });

  group('ralliement', () {
    Future<FakeRepository> withSpot() async {
      final repo = await _repoWithGroup();
      repo.fakeMeetingPoint(
          'g0',
          MeetingSpot(
              GeoPoint(repo.myPosition.latitude + 0.0005,
                  repo.myPosition.longitude),
              'Tente',
              'Tom',
              0));
      return repo;
    }

    testWidgets('pas de rendez-vous : pas de cloche', (tester) async {
      await _open(tester, await _repoWithGroup());
      expect(find.byTooltip('Sonner le ralliement'), findsNothing);
    });

    testWidgets('la cloche de la ligne sonne le ralliement, en un geste',
        (tester) async {
      final repo = await withSpot();
      await _open(tester, repo);
      await tester.tap(find.byTooltip('Sonner le ralliement'));
      await tester.pumpAndSettle();
      expect(repo.rallyCount, 1);
      expect(find.text('Ralliement envoyé'), findsOneWidget);
    });

    testWidgets('depuis la feuille du rendez-vous aussi', (tester) async {
      final repo = await withSpot();
      await _open(tester, repo);
      await tester.tap(find.byTooltip('Rendez-vous'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sonner le ralliement'));
      await tester.pumpAndSettle();
      expect(repo.rallyCount, 1);
    });

    testWidgets('hors ligne : on dit que ce n\'est pas parti', (tester) async {
      final repo = await withSpot()
        ..fakeRelayStatus = RelayStatus.offline;
      await _open(tester, repo);
      await tester.tap(find.byTooltip('Sonner le ralliement'));
      await tester.pumpAndSettle();
      expect(repo.rallyCount, 0);
      expect(find.text('Hors ligne : non envoyé'), findsOneWidget);
    });

    testWidgets('ouvert depuis la notification : la boussole vise le rendez-vous',
        (tester) async {
      final repo = await withSpot();
      await tester.pumpWidget(AppScope(
        repository: repo,
        child: MaterialApp(
            theme: buildDarkTheme(),
            home: const RadarScreen(
                groupId: 'g0',
                groupName: 'Festival',
                headingProvider: NullHeadingProvider(),
                initialTargetId: kPlaceTargetId)),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('guided-place')), findsOneWidget);
    });
  });

  group('réponses au ralliement', () {
    Future<FakeRepository> ringing({
      bool mine = false,
      bool? myAnswer,
      List<String> coming = const [],
      List<String> notComing = const [],
    }) async {
      final repo = await _repoWithGroup();
      repo.fakeMeetingPoint(
          'g0',
          MeetingSpot(
              GeoPoint(repo.myPosition.latitude + 0.0005,
                  repo.myPosition.longitude),
              'Tente',
              'Tom',
              0));
      repo.fakeRally(
          'g0',
          RallyStatus(
              callerName: mine ? 'Marie' : 'Tom',
              label: 'Tente',
              timestampMs: DateTime.now().millisecondsSinceEpoch,
              mine: mine,
              myAnswer: myAnswer,
              coming: coming,
              notComing: notComing));
      return repo;
    }

    testWidgets('pas de ralliement : pas de bandeau', (tester) async {
      await _open(tester, await _repoWithGroup());
      expect(find.text('J\'arrive'), findsNothing);
    });

    testWidgets('un ami sonne : bandeau avec les deux réponses', (tester) async {
      await _open(tester, await ringing());
      expect(find.text('Tom sonne le ralliement'), findsOneWidget);
      expect(find.text('J\'arrive'), findsOneWidget);
      expect(find.text('Je ne viens pas'), findsOneWidget);
    });

    testWidgets('« J\'arrive » : envoyé en un geste et marqué', (tester) async {
      final repo = await ringing();
      await _open(tester, repo);
      await tester.tap(find.text('J\'arrive'));
      await tester.pumpAndSettle();
      expect(repo.rally('g0')!.myAnswer, isTrue);
      expect(find.widgetWithText(FilledButton, 'J\'arrive'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Je ne viens pas'),
          findsOneWidget);
    });

    testWidgets('« Je ne viens pas » puis changement d\'avis', (tester) async {
      final repo = await ringing();
      await _open(tester, repo);
      await tester.tap(find.text('Je ne viens pas'));
      await tester.pumpAndSettle();
      expect(repo.rally('g0')!.myAnswer, isFalse);
      await tester.tap(find.text('J\'arrive'));
      await tester.pumpAndSettle();
      expect(repo.rally('g0')!.myAnswer, isTrue);
    });

    testWidgets('les réponses des autres sont affichées', (tester) async {
      await _open(tester,
          await ringing(coming: ['Anaïs'], notComing: ['Léo']));
      expect(find.byKey(const ValueKey('rally-yes-Anaïs')), findsOneWidget);
      expect(find.byKey(const ValueKey('rally-no-Léo')), findsOneWidget);
    });

    testWidgets('c\'est moi qui ai sonné : je vois les réponses, sans boutons',
        (tester) async {
      await _open(tester, await ringing(mine: true, coming: ['Tom']));
      expect(find.text('Tu as sonné le ralliement'), findsOneWidget);
      expect(find.text('J\'arrive'), findsNothing);
      expect(find.byKey(const ValueKey('rally-yes-Tom')), findsOneWidget);
    });

    testWidgets('hors ligne : la réponse n\'est pas marquée, et on le dit',
        (tester) async {
      final repo = await ringing()
        ..fakeRelayStatus = RelayStatus.offline;
      await _open(tester, repo);
      await tester.tap(find.text('J\'arrive'));
      await tester.pumpAndSettle();
      expect(repo.rally('g0')!.myAnswer, isNull);
      expect(find.text('Hors ligne : non envoyé'), findsOneWidget);
    });

    testWidgets('petit téléphone : bandeau, boussole et liste tiennent',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await _open(tester,
          await ringing(coming: ['Anaïs', 'Tom'], notComing: ['Léo']));
      expect(tester.takeException(), isNull);
      expect(find.text('J\'arrive'), findsOneWidget);
    });

    testWidgets('supprimer le rendez-vous fait disparaître le bandeau',
        (tester) async {
      final repo = await ringing();
      await _open(tester, repo);
      await tester.tap(find.byTooltip('Rendez-vous'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(find.text('Tom sonne le ralliement'), findsNothing);
      expect(find.text('J\'arrive'), findsNothing);
    });
  });

  group('alerte de proximité', () {
    /// Rendez-vous « Tente » visé, à ~56 m au nord ; [nears] compte les alertes.
    Future<FakeRepository> open(WidgetTester tester, List<int> nears,
        {bool radar = false}) async {
      final repo = await _repoWithGroup();
      repo.updateSettings(repo.settings.copyWith(compassView: !radar));
      repo.fakeMeetingPoint(
          'g0', const MeetingSpot(GeoPoint(0.0005, 0), 'Tente', 'Tom', 0));
      await tester.pumpWidget(AppScope(
        repository: repo,
        child: MaterialApp(
            theme: buildDarkTheme(),
            home: RadarScreen(
                groupId: 'g0',
                groupName: 'Festival',
                headingProvider: const NullHeadingProvider(),
                initialTargetId: kPlaceTargetId,
                onNear: () => nears.add(1))),
      ));
      await tester.pumpAndSettle();
      return repo;
    }

    /// Je marche jusqu'à [lat] (le faux dépôt n'a pas de GPS : on actualise).
    Future<void> walkTo(
        WidgetTester tester, FakeRepository repo, double lat) async {
      repo.updateSettings(repo.settings.copyWith(myLat: lat));
      await tester.tap(find.text('Actualiser'));
      await tester.pumpAndSettle();
    }

    testWidgets('loin : ni vibration ni « tout près »', (tester) async {
      final nears = <int>[];
      await open(tester, nears);
      expect(nears, isEmpty);
      expect(find.textContaining('tout près'), findsNothing);
    });

    testWidgets('on arrive à moins de 20 m : une vibration, « tout près »',
        (tester) async {
      final nears = <int>[];
      final repo = await open(tester, nears);
      await walkTo(tester, repo, 0.0004); // ~11 m
      expect(nears.length, 1);
      expect(find.text('Tente · tout près'), findsOneWidget);
      await walkTo(tester, repo, 0.00045); // encore plus près : pas de rappel
      expect(nears.length, 1);
    });

    testWidgets('vue radar : même alerte sur la cible choisie', (tester) async {
      final nears = <int>[];
      final repo = await open(tester, nears, radar: true);
      await walkTo(tester, repo, 0.0004);
      expect(nears.length, 1);
      expect(find.text('Tente · tout près'), findsOneWidget);
    });
  });
}
