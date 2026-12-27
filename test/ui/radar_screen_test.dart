import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/app/heading.dart';
import 'package:friends_localizer/app/heading_providers.dart';
import 'package:friends_localizer/app/sensors.dart';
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
}
