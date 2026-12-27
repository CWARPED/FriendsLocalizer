// lib/mesh/transport.dart
import 'dart:typed_data';

/// Canal de diffusion abstrait. `send` diffuse une trame aux voisins immédiats.
/// La couche BLE native (Plan 3) et le simulateur (ce plan) l'implémentent.
abstract class MeshTransport {
  void send(Uint8List frame);
}

/// Transport réel, démarrable, qui remonte ce qu'il reçoit.
abstract class LinkTransport implements MeshTransport {
  set onFrame(void Function(Uint8List frame)? handler);
  set onNeighbor(void Function()? handler);
  Future<void> start();
  Future<void> stop();
}

/// Diffuse sur plusieurs transports à la fois (relais internet + Bluetooth).
/// Comme le moteur relaie ce qu'il reçoit vers `send`, un téléphone qui a les
/// deux fait naturellement le pont entre ses voisins Bluetooth et internet.
class MultiTransport implements MeshTransport {
  final List<MeshTransport> parts;
  MultiTransport(this.parts);

  @override
  void send(Uint8List frame) {
    for (final p in parts) {
      p.send(frame);
    }
  }
}
