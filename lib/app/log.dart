import 'dart:developer' as dev;

/// Journal minimal : une erreur avalée laisse au moins une trace lisible avec
/// `adb logcat` / la console, au lieu de disparaître en silence.
void logWarn(String where, Object error) {
  dev.log('$where: $error', name: 'fl', level: 900);
  assert(() {
    // ignore: avoid_print
    print('[fl] $where: $error');
    return true;
  }());
}
