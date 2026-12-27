import 'package:flutter_test/flutter_test.dart';
import 'package:friends_localizer/net/url.dart';

void main() {
  test('ws->http et /relay retiré', () {
    expect(directoryBaseFromWs('ws://host:8080/relay'), 'http://host:8080');
    expect(directoryBaseFromWs('wss://host:8080'), 'https://host:8080');
    expect(directoryBaseFromWs('ws://host:8080'), 'http://host:8080');
  });

  test('relayWsUrl ajoute /relay si absent (idempotent)', () {
    expect(relayWsUrl('ws://host:8080'), 'ws://host:8080/relay');
    expect(relayWsUrl('ws://host:8080/'), 'ws://host:8080/relay');
    expect(relayWsUrl('ws://host:8080/relay'), 'ws://host:8080/relay');
    expect(relayWsUrl('  ws://host:8080  '), 'ws://host:8080/relay');
  });

  test('normalizeRelayUrl : schémas tolérés, slash final retiré', () {
    expect(normalizeRelayUrl(' https://d.example/fl/ '), 'wss://d.example/fl');
    expect(normalizeRelayUrl('http://10.0.0.2:8080'), 'ws://10.0.0.2:8080');
    expect(normalizeRelayUrl('d.example/fl'), 'wss://d.example/fl');
    expect(normalizeRelayUrl('wss://d.example'), 'wss://d.example');
    expect(normalizeRelayUrl('   '), '');
  });

  test('isRelayConfigured', () {
    expect(isRelayConfigured(''), isFalse);
    expect(isRelayConfigured('wss://'), isFalse);
    expect(isRelayConfigured('https://d.example'), isFalse);
    expect(isRelayConfigured('wss://d.example/fl'), isTrue);
  });

  test('chemin de proxy conservé pour le relais et l\'annuaire', () {
    expect(relayWsUrl('wss://d.example/fl/'), 'wss://d.example/fl/relay');
    expect(directoryBaseFromWs('wss://d.example/fl'), 'https://d.example/fl');
  });
}
