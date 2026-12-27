import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

class Member {
  final String name;
  final List<int> signPublicKey; // 32 octets Ed25519
  const Member(this.name, this.signPublicKey);
}

/// Valeurs dérivées de Kg (HKDF-SHA256), une par usage : connaître l'une ne
/// permet pas de retrouver les autres ni Kg.
class GroupKeys {
  /// Clé de chiffrement des positions (info "fl-enc"). Ne quitte jamais l'appareil.
  final Uint8List encryption;

  /// Clé de chiffrement des fiches d'annuaire (info "fl-dir"). Ne quitte jamais
  /// l'appareil : le relais ne stocke que des fiches illisibles.
  final Uint8List directory;

  /// Identifiant public du canal sur le relais (info "fl-chan", 32 hex).
  /// Imprévisible : on ne peut pas le deviner sans Kg.
  final String channelId;

  /// Jeton présenté au relais pour lire/écrire ce canal (info "fl-auth").
  /// Le relais le voit, mais il ne sert à rien d'autre qu'à parler au relais.
  final String relayToken;

  /// Emplacement du rendez-vous du groupe dans l'annuaire du relais (info
  /// "fl-rdv-slot", 64 hex) : même forme qu'un emplacement de membre, le
  /// relais ne peut pas les distinguer.
  final String meetingSlot;

  const GroupKeys({
    required this.encryption,
    required this.directory,
    required this.channelId,
    required this.relayToken,
    required this.meetingSlot,
  });
}

/// Un groupe partage un secret [groupSecret] (Kg) et un roster de membres.
class Group {
  final String groupId;
  final Uint8List groupSecret; // Kg, 32 octets
  final List<Member> members;
  Future<GroupKeys>? _keys;

  Group(this.groupId, this.groupSecret, this.members);

  /// Crée un groupe avec un Kg aléatoire de 32 octets.
  static Future<Group> create(String groupId) async {
    final algo = Chacha20.poly1305Aead();
    final key = await algo.newSecretKey();
    final bytes = await key.extractBytes();
    return Group(groupId, Uint8List.fromList(bytes), <Member>[]);
  }

  Future<Uint8List> _derive(String info, int length) async {
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: length);
    final out = await hkdf.deriveKey(
      secretKey: SecretKey(groupSecret),
      nonce: const <int>[], // salt vide (Kg déjà aléatoire)
      info: info.codeUnits,
    );
    return Uint8List.fromList(await out.extractBytes());
  }

  /// Toutes les valeurs dérivées de Kg (calculées une fois, puis mémorisées).
  Future<GroupKeys> keys() => _keys ??= _computeKeys();

  Future<GroupKeys> _computeKeys() async {
    final chan = await _derive('fl-chan', 16);
    final auth = await _derive('fl-auth', 32);
    final rdv = await _derive('fl-rdv-slot', 32);
    return GroupKeys(
      encryption: await _derive('fl-enc', 32),
      directory: await _derive('fl-dir', 32),
      channelId:
          chan.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
      relayToken: base64Url.encode(auth).replaceAll('=', ''),
      meetingSlot: rdv.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
    );
  }

  /// Clé de chiffrement dérivée de Kg via HKDF-SHA256 (info = "fl-enc").
  Future<Uint8List> encryptionKey() async => (await keys()).encryption;

  bool isMember(List<int> signPublicKey) {
    for (final m in members) {
      if (_constEq(m.signPublicKey, signPublicKey)) return true;
    }
    return false;
  }

  static bool _constEq(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
