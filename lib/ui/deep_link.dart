import 'dart:io';
import 'package:flutter/services.dart';

/// Liens `fl://join#…` ouverts depuis une autre app (appareil photo qui lit le
/// QR, messagerie…). Le côté natif (MainActivity) remet le lien par ce canal.
class DeepLinks {
  static const MethodChannel _channel = MethodChannel('fl/link');

  /// Lien qui a lancé l'app, s'il y en a un (remis une seule fois).
  static Future<String?> initial() async {
    if (!Platform.isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>('initial');
    } catch (_) {
      return null;
    }
  }

  /// Écoute les liens reçus pendant que l'app tourne.
  static void listen(void Function(String link) onLink) {
    if (!Platform.isAndroid) return;
    _channel.setMethodCallHandler((call) async {
      final arg = call.arguments;
      if (call.method == 'link' && arg is String) onLink(arg);
    });
  }
}
