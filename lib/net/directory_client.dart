import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

/// Client HTTP de l'annuaire du relais. Il ne transporte que des fiches déjà
/// chiffrées (voir `DirectoryCard`) : le relais ne voit aucun nom.
///
/// Chaque appel est borné dans le temps et lève une exception en cas d'échec
/// réseau : l'appelant décide quoi faire (en général : réessayer plus tard).
class DirectoryClient {
  final String baseUrl; // ex. http://host:8080
  final http.Client _http;
  final Duration timeout;

  DirectoryClient(this.baseUrl,
      {http.Client? client, this.timeout = const Duration(seconds: 8)})
      : _http = client ?? http.Client();

  /// Rejoue UNE fois un appel qui échoue sur la connexion : après un
  /// redémarrage du relais, la connexion gardée ouverte est morte et le
  /// premier appel casse. Dépôt et lecture sont rejouables sans risque.
  Future<http.Response> _twice(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(timeout);
    } on http.ClientException {
      return await call().timeout(timeout);
    }
  }

  Map<String, String> _auth(String token) =>
      {'authorization': 'Bearer $token'};

  /// Dépose ma fiche chiffrée. Renvoie false si le relais la refuse.
  Future<bool> publish({
    required String channel,
    required String token,
    required String slot,
    required Uint8List card,
  }) async {
    final res = await _twice(() => _http.put(
        Uri.parse('$baseUrl/directory/$channel/$slot'),
        headers: _auth(token),
        body: card));
    return res.statusCode == 204;
  }

  /// Fiches chiffrées du canal (liste vide si refus ou erreur serveur).
  Future<List<Uint8List>> cards({
    required String channel,
    required String token,
  }) async {
    final res = await _twice(() => _http
        .get(Uri.parse('$baseUrl/directory/$channel'), headers: _auth(token)));
    if (res.statusCode != 200) return const [];
    final list = json.decode(res.body) as List;
    return [for (final e in list) base64.decode(e as String)];
  }

  /// Retire ma fiche (quand je quitte le groupe).
  Future<void> remove({
    required String channel,
    required String token,
    required String slot,
  }) async {
    await _http
        .delete(Uri.parse('$baseUrl/directory/$channel/$slot'),
            headers: _auth(token))
        .timeout(timeout);
  }

  void close() => _http.close();
}
