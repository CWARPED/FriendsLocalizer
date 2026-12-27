import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import '../mesh/transport.dart';

/// État du lien avec le relais.
enum LinkState {
  /// Arrêté (pas de tentative en cours).
  stopped,

  /// Tentative de connexion en cours.
  connecting,

  /// Connecté au relais.
  connected,

  /// Relais injoignable : nouvelle tentative programmée.
  waiting,
}

/// Transport mesh par WebSocket vers le serveur relais (Plan 5).
/// `send` pousse la trame binaire ; les trames entrantes vont à [onFrame].
///
/// Auto-reconnectant : si la connexion tombe (changement Wi-Fi/4G, NAT coupé,
/// relais redémarré), il se rebranche tout seul avec un backoff. Un ping
/// régulier garde la ligne au chaud (sinon les NAT/pare-feux effacent la route
/// en silence et le relais ne peut plus nous joindre).
///
/// À chaque (re)connexion il s'abonne à ses canaux (un par groupe) : le relais
/// ne lui transmet que les trames de ces canaux.
class ServerGatewayTransport implements LinkTransport {
  final String url;
  WebSocketChannel? _channel;
  bool _wantConnected = false; // false après stop() : ne pas se reconnecter
  Timer? _reconnectTimer;
  int _backoffMs = 1000;
  int _generation = 0; // invalide les tentatives de connexion dépassées
  LinkState _state = LinkState.stopped;
  List<(String, String)> _subscriptions = const [];

  /// Intervalle de ping (battement de cœur).
  static const Duration _pingInterval = Duration(seconds: 25);
  static const Duration _connectTimeout = Duration(seconds: 10);
  static const int _maxBackoffMs = 30000;

  @override
  void Function(Uint8List frame)? onFrame;
  @override
  void Function()? onNeighbor;

  /// Appelé à chaque changement d'état du lien.
  void Function(LinkState state)? onState;

  ServerGatewayTransport(this.url);

  /// Vrai tant qu'une connexion est ouverte.
  bool get isConnected => _channel != null;
  LinkState get state => _state;

  void _setState(LinkState s) {
    if (_state == s) return;
    _state = s;
    onState?.call(s);
  }

  /// Canaux (paires canal/jeton) à suivre. Renvoyés au relais tout de suite si
  /// on est connecté, et à chaque reconnexion.
  void setSubscriptions(List<(String, String)> subscriptions) {
    _subscriptions = List.unmodifiable(subscriptions);
    _sendSubscriptions();
  }

  void _sendSubscriptions() {
    _channel?.sink.add(json.encode({
      'sub': [
        for (final (c, t) in _subscriptions) [c, t],
      ],
    }));
  }

  @override
  Future<void> start() {
    _wantConnected = true;
    if (_channel != null) return Future.value(); // déjà connecté
    _reconnectTimer?.cancel();
    return _connectOnce();
  }

  Future<void>? _connecting;

  /// Une seule tentative à la fois : des appels rapprochés partagent la même.
  Future<void> _connectOnce() =>
      _connecting ??= _connect().whenComplete(() => _connecting = null);

  Future<void> _connect() async {
    final gen = ++_generation;
    _setState(LinkState.connecting);
    final WebSocketChannel channel;
    try {
      channel = IOWebSocketChannel.connect(
        Uri.parse(url),
        pingInterval: _pingInterval,
        connectTimeout: _connectTimeout,
      );
      await channel.ready.timeout(_connectTimeout);
    } catch (_) {
      // relais injoignable (ou adresse invalide) : on retentera (backoff).
      if (gen == _generation && _wantConnected) _scheduleReconnect();
      return;
    }
    if (gen != _generation || !_wantConnected) {
      channel.sink.close(); // tentative dépassée (stop ou autre connexion)
      return;
    }
    _channel = channel;
    _backoffMs = 1000; // reset du backoff après une connexion réussie
    _setState(LinkState.connected);
    _sendSubscriptions();
    onNeighbor?.call();
    channel.stream.listen(
      (data) {
        if (data is List<int>) onFrame?.call(Uint8List.fromList(data));
      },
      onError: (_) => _onClosed(channel),
      onDone: () => _onClosed(channel),
      cancelOnError: true,
    );
  }

  void _onClosed(WebSocketChannel closed) {
    if (!identical(_channel, closed)) return; // fermeture d'un ancien canal
    _channel = null;
    if (_wantConnected) {
      _scheduleReconnect();
    } else {
      _setState(LinkState.stopped);
    }
  }

  void _scheduleReconnect() {
    _setState(LinkState.waiting);
    _reconnectTimer?.cancel();
    final delay = _backoffMs;
    _backoffMs = (_backoffMs * 2).clamp(1000, _maxBackoffMs);
    _reconnectTimer = Timer(Duration(milliseconds: delay), () {
      if (_wantConnected) _connectOnce();
    });
  }

  @override
  Future<void> stop() async {
    _wantConnected = false;
    _generation++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final c = _channel;
    _channel = null;
    _setState(LinkState.stopped);
    await c?.sink.close();
  }

  @override
  void send(Uint8List frame) {
    _channel?.sink.add(frame);
  }
}
