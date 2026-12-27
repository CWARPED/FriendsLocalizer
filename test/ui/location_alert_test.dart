import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/app/heading_providers.dart';
import 'package:friends_localizer/ui/app_scope.dart';
import 'package:friends_localizer/ui/fake_repository.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/screens/radar_screen.dart';
import 'package:friends_localizer/ui/screens/settings_screen.dart';
import 'package:friends_localizer/ui/widgets/location_alert.dart';

/// Téléphone simulé : un problème de localisation, levé par le bouton.
class FakeLocationAccess implements LocationAccess {
  LocationProblem? current;

  /// Le bouton corrige-t-il vraiment (l'utilisateur accepte) ?
  final bool fixWorks;
  final List<LocationProblem> fixed = [];
  FakeLocationAccess(this.current, {this.fixWorks = true});

  @override
  Future<LocationProblem?> problem() async => current;

  @override
  Future<void> fix(LocationProblem problem) async {
    fixed.add(problem);
    if (fixWorks) current = null;
  }
}

Future<void> _alert(WidgetTester tester, FakeLocationAccess access,
    {VoidCallback? onResolved}) async {
  await tester.pumpWidget(MaterialApp(
    theme: buildDarkTheme(),
    home: Scaffold(
        body: LocationAlert(access: access, onResolved: onResolved)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tout va bien : aucun bandeau', (tester) async {
    await _alert(tester, FakeLocationAccess(null));
    expect(find.byType(TextButton), findsNothing);
    expect(find.byIcon(Icons.location_off), findsNothing);
  });

  testWidgets('GPS éteint : bandeau, « Allumer » corrige et relance',
      (tester) async {
    final access = FakeLocationAccess(LocationProblem.gpsOff);
    var resolved = 0;
    await _alert(tester, access, onResolved: () => resolved++);
    expect(find.text('GPS éteint'), findsOneWidget);
    await tester.tap(find.text('Allumer'));
    await tester.pumpAndSettle();
    expect(access.fixed, [LocationProblem.gpsOff]);
    expect(find.text('GPS éteint'), findsNothing);
    expect(resolved, 1);
  });

  testWidgets('localisation refusée : le bandeau reste si l\'on refuse encore',
      (tester) async {
    final access =
        FakeLocationAccess(LocationProblem.denied, fixWorks: false);
    var resolved = 0;
    await _alert(tester, access, onResolved: () => resolved++);
    expect(find.text('Localisation refusée'), findsOneWidget);
    await tester.tap(find.text('Autoriser'));
    await tester.pumpAndSettle();
    expect(find.text('Localisation refusée'), findsOneWidget);
    expect(resolved, 0);
  });

  testWidgets('corrigé dans les réglages du téléphone : disparaît au retour',
      (tester) async {
    final access = FakeLocationAccess(LocationProblem.gpsOff);
    await _alert(tester, access);
    access.current = null; // l'utilisateur rallume le GPS hors de l'app
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('GPS éteint'), findsNothing);
  });

  testWidgets('la boussole affiche le bandeau', (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    await repo.createGroup('Amis');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
          theme: buildDarkTheme(),
          home: RadarScreen(
              groupId: 'g0',
              groupName: 'Amis',
              headingProvider: const NullHeadingProvider(),
              locationAccess: FakeLocationAccess(LocationProblem.denied))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Localisation refusée'), findsOneWidget);
    await tester.tap(find.text('Autoriser'));
    await tester.pumpAndSettle();
    expect(find.text('Localisation refusée'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('réglages : plus de section « Ma position » sur téléphone',
      (tester) async {
    // Les tests tournent hors téléphone : seule la saisie « ordinateur » existe.
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(theme: buildDarkTheme(), home: const SettingsScreen()),
    ));
    expect(find.text('Position GPS active'), findsNothing);
    expect(find.text('Autoriser la localisation'), findsNothing);
  });
}
