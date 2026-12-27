import 'dart:io';
import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel('fl/haptics');

/// Vibration « tu y es » : deux impulsions nettes, sensibles téléphone en
/// main. Passe par le côté natif (MainActivity) sur Android ; ailleurs, ou en
/// cas d'échec, simple retour haptique du système.
Future<void> vibrateArrived() async {
  try {
    if (Platform.isAndroid) {
      await _channel.invokeMethod<void>('arrived');
      return;
    }
  } catch (_) {
    // canal absent : on retombe sur le retour haptique standard
  }
  try {
    await HapticFeedback.heavyImpact();
  } catch (_) {}
}
