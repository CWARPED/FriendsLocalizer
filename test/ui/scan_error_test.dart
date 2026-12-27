import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/widgets/scan_error.dart';

Future<void> _show(WidgetTester tester, ScanError w) async {
  await tester.pumpWidget(
      MaterialApp(theme: buildDarkTheme(), home: Scaffold(body: w)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('caméra refusée : on le dit, avec un bouton pour autoriser',
      (tester) async {
    var fixed = 0;
    await _show(
        tester, ScanError(denied: true, detail: '', onFix: () => fixed++));
    expect(find.text('Caméra refusée'), findsOneWidget);
    await tester.tap(find.text('Autoriser'));
    expect(fixed, 1);
  });

  testWidgets('autre panne : message, détail technique et « Réessayer »',
      (tester) async {
    var retried = 0;
    await _show(
        tester,
        ScanError(
            denied: false, detail: 'genericError', onFix: () => retried++));
    expect(find.text('Caméra indisponible'), findsOneWidget);
    expect(find.text('genericError'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    expect(retried, 1);
  });
}
