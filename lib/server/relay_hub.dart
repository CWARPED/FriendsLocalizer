import 'dart:typed_data';
import '../crypto/envelope.dart';
import '../mesh/scheduler.dart';
import '../mesh/seen_cache.dart';
import 'channel_registry.dart';

/// Relais internet de trames chiffrées opaques entre clients connectés.
/// Dédup par msgId + décrément de TTL + diffusion. Ne déchiffre JAMAIS.
///
/// Cloisonné : une trame n'est transmise qu'aux connexions abonnées à au moins
/// un canal (groupe) en commun avec l'émetteur. Une connexion sans abonnement
/// valide n'envoie et ne reçoit rien.
class RelayHub {
  final SeenCache _seen;
  final MeshScheduler _scheduler;
  final ChannelRegistry registry;

  /// Taille maximale d'une trame (octets). Une position chiffrée en fait ~300.
  final int maxFrameBytes;

  /// Débit par connexion : réserve de [burst] trames, rechargée à
  /// [framesPerSecond]. Au-delà, les trames sont jetées.
  final int burst;
  final int framesPerSecond;
  final int maxChannelsPerConnection;

  int _nextId = 0;
  final Map<int, _Conn> _conns = {};

  RelayHub({
    required MeshScheduler scheduler,
    required this.registry,
    int seenTtlMs = 60000,
    this.maxFrameBytes = 4096,
    this.burst = 200,
    this.framesPerSecond = 50,
    this.maxChannelsPerConnection = 32,
  })  : _scheduler = scheduler,
        _seen = SeenCache(scheduler: scheduler, ttlMs: seenTtlMs);

  int connect(void Function(Uint8List frame) send) {
    final id = _nextId++;
    _conns[id] = _Conn(send, burst.toDouble(), _scheduler.nowMs());
    return id;
  }

  void disconnect(int connId) => _conns.remove(connId);
  int get connectionCount => _conns.length;

  /// Remplace les abonnements de la connexion par les canaux de [wanted]
  /// (paires canal/jeton) dont le jeton est accepté. Renvoie le nombre retenu.
  int subscribe(int connId, List<(String, String)> wanted) {
    final conn = _conns[connId];
    if (conn == null) return 0;
    conn.channels.clear();
    for (final (channel, token) in wanted) {
      if (conn.channels.length >= maxChannelsPerConnection) break;
      if (registry.authorize(channel, token)) conn.channels.add(channel);
    }
    return conn.channels.length;
  }

  /// À appeler régulièrement : libère la mémoire du cache anti-doublon.
  void purge() => _seen.purgeExpired();

  bool _allow(_Conn c) {
    final now = _scheduler.nowMs();
    final elapsed = now - c.lastRefillMs;
    if (elapsed > 0) {
      c.tokens = (c.tokens + elapsed * framesPerSecond / 1000.0)
          .clamp(0, burst.toDouble());
      c.lastRefillMs = now;
    }
    if (c.tokens < 1) return false;
    c.tokens -= 1;
    return true;
  }

  void ingest(int fromConnId, Uint8List frame) {
    final from = _conns[fromConnId];
    if (from == null || from.channels.isEmpty) return;
    if (frame.length > maxFrameBytes) return;
    if (!_allow(from)) return;
    final Envelope env;
    try {
      env = Envelope.fromBytes(frame);
    } catch (_) {
      return;
    }
    if (_seen.seen(env.msgId)) return;
    _seen.mark(env.msgId);
    if (env.ttl <= 1) return;
    final relayed = env.withDecrementedTtl().toBytes();
    for (final entry in _conns.entries) {
      if (entry.key == fromConnId) continue;
      final to = entry.value;
      if (!to.channels.any(from.channels.contains)) continue;
      to.send(relayed);
    }
  }
}

class _Conn {
  final void Function(Uint8List frame) send;
  final Set<String> channels = {};
  double tokens;
  int lastRefillMs;
  _Conn(this.send, this.tokens, this.lastRefillMs);
}
