import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/ui/festival_controller.dart';
import 'package:friends_localizer/ui/theme.dart';
import 'package:friends_localizer/ui/widgets/festival_mode_card.dart';

/// Téléphone simulé : on règle ce qui est accordé ou non.
class FakeFestival implements FestivalController {
  bool on;
  bool gps, location, always, notifications, battery;
  bool startAllowed;
  int? untilMs;
  int minutes;
  final List<String> calls = [];

  FakeFestival({
    this.on = false,
    this.gps = true,
    this.location = true,
    this.always = true,
    this.notifications = true,
    this.battery = true,
    this.startAllowed = true,
    this.untilMs,
    this.minutes = 0,
  });

  @override
  Future<FestivalStatus> status() async => FestivalStatus(
      on: on,
      gpsOn: gps,
      locationGranted: location,
      locationAlways: always,
      notifications: notifications,
      batteryUnrestricted: battery,
      untilMs: untilMs,
      durationMinutes: minutes);

  @override
  Future<void> setDuration(int m) async {
    calls.add('duration $m');
    minutes = m;
    untilMs = m == 0
        ? null
        : DateTime.now().millisecondsSinceEpoch + m * 60000;
  }

  @override
  Future<bool> start() async {
    calls.add('start');
    if (startAllowed) on = true;
    return startAllowed;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    on = false;
  }

  @override
  Future<void> fixGps() async {
    calls.add('gps');
    gps = true;
  }

  @override
  Future<void> fixLocation() async {
    calls.add('location');
    location = always = true;
  }

  @override
  Future<void> fixNotifications() async {
    calls.add('notifications');
    notifications = true;
  }

  @override
  Future<void> fixBattery() async {
    calls.add('battery');
    battery = true;
  }
}

Future<void> _show(WidgetTester tester, FakeFestival f) async {
  await tester.pumpWidget(MaterialApp(
    theme: buildDarkTheme(),
    home: Scaffold(body: FestivalModeCard(controller: f)),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mode éteint : pas de bilan', (tester) async {
    await _show(tester, FakeFestival(battery: false));
    expect(find.textContaining('prêt'), findsNothing);
    expect(find.textContaining('Batterie'), findsNothing);
  });

  testWidgets('mode actif et tout accordé : « Tout est prêt »',
      (tester) async {
    await _show(tester, FakeFestival(on: true));
    expect(find.text('Tout est prêt'), findsOneWidget);
    for (final fix in ['Allumer', 'Autoriser', 'Régler', 'Corriger']) {
      expect(find.text(fix), findsNothing);
    }
  });

  testWidgets('chaque réglage gênant a sa ligne et son bouton', (tester) async {
    final f = FakeFestival(
        on: true,
        gps: false,
        always: false,
        notifications: false,
        battery: false);
    await _show(tester, f);
    expect(find.text('Tout est prêt'), findsNothing);
    expect(find.text('GPS éteint'), findsOneWidget);
    expect(find.textContaining('Toujours'), findsOneWidget);
    expect(find.text('Notifications bloquées'), findsOneWidget);
    expect(find.textContaining('Batterie'), findsOneWidget);

    await tester.tap(find.text('Allumer'));
    await tester.pumpAndSettle();
    expect(find.text('GPS éteint'), findsNothing);
    await tester.tap(find.text('Régler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Autoriser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Corriger'));
    await tester.pumpAndSettle();
    expect(f.calls, ['gps', 'location', 'notifications', 'battery']);
    expect(find.text('Tout est prêt'), findsOneWidget);
  });

  testWidgets('localisation refusée : ligne dédiée (pas « Toujours »)',
      (tester) async {
    await _show(
        tester, FakeFestival(on: true, location: false, always: false));
    expect(find.text('Localisation refusée'), findsOneWidget);
    expect(find.textContaining('Toujours'), findsNothing);
  });

  testWidgets('activer : démarre puis affiche le bilan', (tester) async {
    final f = FakeFestival(battery: false);
    await _show(tester, f);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(f.on, isTrue);
    expect(find.textContaining('Batterie'), findsOneWidget);
  });

  testWidgets('activer refusé : reste éteint et dit pourquoi', (tester) async {
    final refused = FakeFestival(startAllowed: false);
    await _show(tester, refused);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(refused.on, isFalse);
    expect(find.textContaining('Autorise la localisation'), findsOneWidget);
  });

  testWidgets('mode éteint : pas de ligne de durée', (tester) async {
    await _show(tester, FakeFestival());
    expect(find.text('Sans limite'), findsNothing);
    expect(find.text('Changer'), findsNothing);
  });

  testWidgets('mode actif sans durée : « Sans limite », modifiable',
      (tester) async {
    await _show(tester, FakeFestival(on: true));
    expect(find.text('Sans limite'), findsOneWidget);
    expect(find.text('Changer'), findsOneWidget);
  });

  testWidgets('mode actif avec heure d\'arrêt : elle est affichée',
      (tester) async {
    final until = DateTime.now().add(const Duration(hours: 2));
    await _show(
        tester,
        FakeFestival(
            on: true, untilMs: until.millisecondsSinceEpoch, minutes: 240));
    expect(find.textContaining('Arrêt à '), findsOneWidget);
    expect(find.text('Sans limite'), findsNothing);
  });

  testWidgets('Changer : choisir 4 h fixe l\'heure d\'arrêt', (tester) async {
    final f = FakeFestival(on: true);
    await _show(tester, f);
    await tester.tap(find.text('Changer'));
    await tester.pumpAndSettle();
    expect(find.text('1 h'), findsOneWidget);
    expect(find.text('12 h'), findsOneWidget);
    await tester.tap(find.text('4 h'));
    await tester.pumpAndSettle();
    expect(f.calls, ['duration 240']);
    expect(find.textContaining('Arrêt à '), findsOneWidget);
    expect(find.text('1 h'), findsNothing); // feuille refermée
  });

  testWidgets('Changer : revenir à « Sans limite »', (tester) async {
    final f = FakeFestival(on: true, minutes: 60);
    await f.setDuration(60);
    f.calls.clear();
    await _show(tester, f);
    await tester.tap(find.text('Changer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sans limite'));
    await tester.pumpAndSettle();
    expect(f.calls, ['duration 0']);
    expect(find.text('Sans limite'), findsOneWidget);
    expect(find.textContaining('Arrêt à '), findsNothing);
  });

  testWidgets('24 h fait partie des durées proposées', (tester) async {
    final f = FakeFestival(on: true);
    await _show(tester, f);
    await tester.tap(find.text('Changer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('24 h'));
    await tester.pumpAndSettle();
    expect(f.calls, ['duration 1440']);
  });

  testWidgets('« Autre… » : durée libre, en heures', (tester) async {
    final f = FakeFestival(on: true);
    await _show(tester, f);
    await tester.tap(find.text('Changer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Autre…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '36');
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(f.calls, ['duration 2160']);
    expect(find.textContaining('Arrêt à '), findsOneWidget);
  });

  testWidgets('durée libre : vide, zéro ou trop longue = refusée',
      (tester) async {
    final f = FakeFestival(on: true);
    await _show(tester, f);
    await tester.tap(find.text('Changer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Autre…'));
    await tester.pumpAndSettle();
    for (final bad in ['', '0', '999']) {
      await tester.enterText(find.byType(TextField), bad);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(f.calls, isEmpty, reason: '« $bad »');
    }
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(f.calls, isEmpty);
  });

  testWidgets('durée libre déjà choisie : rappelée et cochée', (tester) async {
    final f = FakeFestival(on: true);
    await f.setDuration(36 * 60);
    f.calls.clear();
    await _show(tester, f);
    await tester.tap(find.text('Changer'));
    await tester.pumpAndSettle();
    expect(find.text('Autre… (36 h)'), findsOneWidget);
  });
}
