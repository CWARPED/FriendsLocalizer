/// Relais utilisé par défaut par l'app tant que l'utilisateur n'en a pas choisi
/// d'autre (réglages ou invitation).
const String kDefaultRelayUrl = 'wss://cwarp.fr/fl';

String _trimSlashes(String s) {
  var u = s.trim();
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  return u;
}

/// Met une adresse de relais saisie à la main sous forme `ws://` / `wss://` :
/// `https://x` -> `wss://x`, `http://x` -> `ws://x`, `x` -> `wss://x`.
/// Chaîne vide si rien n'est saisi.
String normalizeRelayUrl(String input) {
  final u = _trimSlashes(input);
  if (u.isEmpty) return '';
  if (u.startsWith('ws://') || u.startsWith('wss://')) return u;
  if (u.startsWith('https://')) return 'wss://${u.substring(8)}';
  if (u.startsWith('http://')) return 'ws://${u.substring(7)}';
  return 'wss://$u';
}

/// Vrai si [serverUrl] ressemble à une adresse de relais utilisable.
bool isRelayConfigured(String serverUrl) {
  final u = serverUrl.trim();
  final rest = u.startsWith('wss://')
      ? u.substring(6)
      : u.startsWith('ws://')
          ? u.substring(5)
          : '';
  return rest.isNotEmpty && Uri.tryParse(u) != null;
}

/// URL WebSocket complète du relais : ajoute `/relay` si absent (idempotent).
/// L'utilisateur peut donc saisir `ws://host:8080` ou `ws://host:8080/relay`.
String relayWsUrl(String serverUrl) {
  final u = _trimSlashes(serverUrl);
  return u.endsWith('/relay') ? u : '$u/relay';
}

/// Déduit l'URL de base HTTP de l'annuaire à partir de l'URL WebSocket du relais.
/// `ws://host/relay` -> `http://host` ; `wss://host` -> `https://host`.
String directoryBaseFromWs(String wsUrl) {
  var u = _trimSlashes(wsUrl);
  if (u.endsWith('/relay')) u = u.substring(0, u.length - '/relay'.length);
  if (u.startsWith('wss://')) return 'https://${u.substring('wss://'.length)}';
  if (u.startsWith('ws://')) return 'http://${u.substring('ws://'.length)}';
  return u;
}
