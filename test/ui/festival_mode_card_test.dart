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
  final List<String> calls = [];

  FakeFestival({
    this.on = false,
    this.gps = true,
    this.location = true,
    this.always = true,
    this.notifications = true,
    this.battery = true,
    this.startAllowed = true,
  });

  @override
  Future<FestivalStatus> status() async => FestivalStatus(
      on: on,
      gpsOn: gps,
      locationGranted: location,
      locationAlways: always,
      notifications: notifications,
      batteryUnrestricted: battery);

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
    expect(find.textContaining('Prêt'), findsNothing);
    expect(find.textContaining('Batterie'), findsNothing);
  });

  testWidgets('mode actif et tout accordé : « Prêt pour le festival »',
      (tester) async {
    await _show(tester, FakeFestival(on: true));
    expect(find.text('Prêt pour le festival'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('chaque réglage gênant a sa ligne et son bouton', (tester) async {
    final f = FakeFestival(
        on: true,
        gps: false,
        always: false,
        notifications: false,
        battery: false);
    await _show(tester, f);
    expect(find.text('Prêt pour le festival'), findsNothing);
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
    expect(find.text('Prêt pour le festival'), findsOneWidget);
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
}
