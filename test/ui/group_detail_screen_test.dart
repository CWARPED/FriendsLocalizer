import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/app_scope.dart';
import 'package:friends_localizer/ui/fake_repository.dart';
import 'package:friends_localizer/ui/screens/group_detail_screen.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/screens/invite_screen.dart';

void main() {
  testWidgets('affiche les membres (moi repéré) et le bouton d\'invitation', (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    final g = await repo.createGroup('Festival');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
          theme: buildDarkTheme(), home: GroupDetailScreen(groupId: g.id)),
    ));
    expect(find.text('Tom'), findsOneWidget);
    expect(find.text('moi'), findsOneWidget);
    expect(find.text('Ajouter des membres'), findsOneWidget);
  });

  testWidgets('le menu permet de voir l\'invitation', (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    final g = await repo.createGroup('Festival');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
          theme: buildDarkTheme(), home: GroupDetailScreen(groupId: g.id)),
    ));
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir l\'invitation'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Copier le lien'), findsOneWidget);
  });

  testWidgets('quitter un groupe (avec confirmation) le retire', (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    final g = await repo.createGroup('Festival');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
        theme: buildDarkTheme(),
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => GroupDetailScreen(groupId: g.id)),
        ),
      ),
    ));
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitter le groupe'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Quitter'));
    await tester.pumpAndSettle();
    expect(repo.groups.any((x) => x.id == g.id), isFalse);
  });

  testWidgets('le bouton « Ajouter des membres » ouvre l\'invitation',
      (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    final g = await repo.createGroup('Festival');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
          theme: buildDarkTheme(), home: GroupDetailScreen(groupId: g.id)),
    ));
    await tester.tap(find.text('Ajouter des membres'));
    await tester.pumpAndSettle();
    expect(find.byType(InviteScreen), findsOneWidget);
  });

  testWidgets('retirer un membre : confirmation, puis il disparaît',
      (tester) async {
    final repo = FakeRepository();
    await repo.createIdentity('Marie');
    final g = await repo.createGroup('Festival');
    await tester.pumpWidget(AppScope(
      repository: repo,
      child: MaterialApp(
          theme: buildDarkTheme(), home: GroupDetailScreen(groupId: g.id)),
    ));
    // Un bouton par autre membre, aucun sur ma ligne.
    expect(find.byTooltip('Retirer du groupe'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Retirer du groupe').first);
    await tester.pumpAndSettle();
    expect(find.text('Retirer Tom ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Tom'), findsOneWidget);

    await tester.tap(find.byTooltip('Retirer du groupe').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();
    expect(find.text('Tom'), findsNothing);
    expect(find.text('Anaïs'), findsOneWidget);
    expect(find.text('Marie'), findsOneWidget);
  });
}
