import 'dart:convert';
import 'dart:typed_data';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'relay_hub.dart';

String? _bearer(Request req) {
  final h = req.headers['authorization'];
  if (h == null || !h.startsWith('Bearer ')) return null;
  return h.substring(7).trim();
}

/// Lit le corps en s'arrêtant dès que [max] octets sont dépassés (`null`).
Future<Uint8List?> _readCapped(Request req, int max) async {
  final declared = req.contentLength;
  if (declared != null && declared > max) return null;
  final b = BytesBuilder(copy: false);
  await for (final chunk in req.read()) {
    if (b.length + chunk.length > max) return null;
    b.add(chunk);
  }
  return b.toBytes();
}

/// Construit le handler shelf : /health, /directory (REST), /relay (WebSocket).
/// Le serveur ne déchiffre rien ; il relaie des trames opaques et garde des
/// fiches d'annuaire chiffrées qu'il ne peut pas lire. Chaque accès à un canal
/// (groupe) exige le jeton de ce canal.
Handler buildServer({required RelayHub hub}) {
  final registry = hub.registry;
  final router = Router();

  router.get('/health', (Request req) => Response.ok('ok'));

  router.put('/directory/<channel>/<slot>',
      (Request req, String channel, String slot) async {
    final token = _bearer(req);
    if (token == null) return Response(401);
    final body = await _readCapped(req, registry.maxCardBytes);
    if (body == null) return Response(413);
    return registry.putCard(channel, token, slot, body)
        ? Response(204)
        : Response(403);
  });

  router.delete('/directory/<channel>/<slot>',
      (Request req, String channel, String slot) {
    final token = _bearer(req);
    if (token == null) return Response(401);
    return registry.removeCard(channel, token, slot)
        ? Response(204)
        : Response(403);
  });

  router.get('/directory/<channel>', (Request req, String channel) {
    final token = _bearer(req);
    if (token == null) return Response(401);
    final cards = registry.cards(channel, token);
    if (cards == null) return Response(403);
    return Response.ok(json.encode(cards.map(base64.encode).toList()),
        headers: {'content-type': 'application/json'});
  });

  router.get(
    '/relay',
    webSocketHandler(
      (WebSocketChannel channel, String? protocol) {
        final connId = hub.connect((frame) => channel.sink.add(frame));
        channel.stream.listen(
          (data) {
            if (data is List<int>) {
              hub.ingest(connId, Uint8List.fromList(data));
            } else if (data is String) {
              final subs = _parseSubscribe(data);
              if (subs != null) hub.subscribe(connId, subs);
            }
          },
          onDone: () => hub.disconnect(connId),
          onError: (_) => hub.disconnect(connId),
        );
      },
      // Ping régulier : garde la connexion au chaud (NAT/pare-feu) et permet de
      // détecter et purger les clients réellement morts.
      pingInterval: const Duration(seconds: 30),
    ),
  );
  return router.call;
}

/// Message texte d'abonnement : `{"sub":[["<canal>","<jeton>"], ...]}`.
List<(String, String)>? _parseSubscribe(String text) {
  if (text.length > 8192) return null;
  try {
    final m = json.decode(text);
    if (m is! Map || m['sub'] is! List) return null;
    final out = <(String, String)>[];
    for (final e in m['sub'] as List) {
      if (e is List && e.length == 2 && e[0] is String && e[1] is String) {
        out.add((e[0] as String, e[1] as String));
      }
    }
    return out;
  } catch (_) {
    return null;
  }
}
