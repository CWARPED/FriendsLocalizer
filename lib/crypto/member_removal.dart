import 'dart:convert';
import 'dart:typed_data';
import 'aead.dart';
import 'group.dart';
import 'identity.dart';
import 'signing.dart';

/// Avis de retrait : « X ne fait plus partie du groupe », posé par un membre
/// à la place de la fiche d'annuaire de X.
///
/// Sert à effacer un membre fantôme (app désinstallée, téléphone perdu) qui
/// ne peut plus dire lui-même qu'il part. Ce n'est PAS une exclusion : X
/// garde le secret du groupe, et s'il rouvre l'app sa fiche remplace l'avis,
/// donc il revient.
///
/// Signé par celui qui retire, chiffré avec la clé d'annuaire : le relais ne
/// peut ni le lire ni en fabriquer un.
class MemberRemoval {
  /// Clé publique de signature du membre retiré.
  final Uint8List target;

  /// Clé publique de celui qui a retiré.
  final Uint8List by;
  const MemberRemoval(this.target, this.by);

  static List<int> _signed(String groupId, List<int> target, List<int> by) =>
      [...utf8.encode('fl-rm-v1|$groupId|'), ...target, ...by];

  static Future<Uint8List> seal({
    required Identity me,
    required Group group,
    required List<int> target,
  }) async {
    final sig = await Signing.sign(
        _signed(group.groupId, target, me.signPublicKey), me);
    final clear = utf8.encode(json.encode({
      'k': 'rm',
      't': base64.encode(target),
      'p': base64.encode(me.signPublicKey),
      's': base64.encode(sig),
    }));
    return Aead.encrypt(clear, (await group.keys()).directory);
  }

  /// Renvoie `null` si ce n'est pas un avis de retrait valide pour [group].
  static Future<MemberRemoval?> open(Uint8List blob, Group group) async {
    try {
      if (blob.length < 28) return null;
      final clear = await Aead.decrypt(blob, (await group.keys()).directory);
      final m = json.decode(utf8.decode(clear)) as Map<String, dynamic>;
      if (m['k'] != 'rm') return null;
      final target = base64.decode(m['t'] as String);
      final by = base64.decode(m['p'] as String);
      final sig = base64.decode(m['s'] as String);
      if (target.length != 32 || by.length != 32) return null;
      final ok =
          await Signing.verify(_signed(group.groupId, target, by), sig, by);
      return ok ? MemberRemoval(target, by) : null;
    } catch (_) {
      return null;
    }
  }
}
