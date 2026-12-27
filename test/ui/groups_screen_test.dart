import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/app_scope.dart';
import 'package:friends_localizer/ui/fake_repository.dart';
import 'package:friends_localizer/ui/models.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/widgets/app_card.dart';
import 'package:friends_localizer/ui/screens/groups_screen.dart';
import 'package:friends_localizer/ui/screens/radar_screen.dart';

Widget _app(FakeRepository repo) => AppScope(
      repository: repo,
      child: MaterialApp(theme: buildDarkTheme(), home: const GroupsScreen()),
    );

void main() {
  testWidgets('accueil : toucher un groupe ouvre directement son radar',
      (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    await repo.createGroup('Festival');
    await tester.pumpWidget(_app(repo));
    expect(find.widgetWithText(AppCard, 'Festival'), findsOneWidget);
    await tester.tap(find.text('Festival'));
    await tester.pumpAndSettle();
    expect(find.byType(RadarScreen), findsOneWidget);
    // Un seul geste : la demande est déjà partie, les amis sont affichés.
    expect(repo.requestCount, 1);
    expect(find.textContaining('Tom'), findsWidgets);
  });

  testWidgets('accueil : état vide + boutons Créer / Rejoindre', (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    await tester.pumpWidget(_app(repo));
    expect(find.textContaining('Aucun groupe'), findsOneWidget);
    expect(find.text('Créer'), findsOneWidget);
    expect(find.text('Rejoindre'), findsOneWidget);
  });

  testWidgets('accueil : alerte si le relais n\'est pas configuré / hors ligne',
      (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    await tester.pumpWidget(_app(repo));
    expect(find.textContaining('relais'), findsNothing); // connecté : rien
    repo.fakeRelayStatus = RelayStatus.offline;
    repo.updateSettings(repo.settings);
    await tester.pump();
    expect(find.textContaining('injoignable'), findsOneWidget);
    repo.updateSettings(const AppSettings(serverUrl: ''));
    await tester.pump();
    expect(find.textContaining('Aucun relais'), findsOneWidget);
  });
}
