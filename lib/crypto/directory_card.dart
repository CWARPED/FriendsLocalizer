import 'dart:convert';
import 'dart:typed_data';
import 'aead.dart';
import 'group.dart';
import 'identity.dart';
import 'signing.dart';

/// Fiche d'annuaire d'un membre : « je m'appelle X, voici ma clé publique ».
///
/// Elle est signée par le membre (personne d'autre ne peut la réécrire à sa
/// place) puis chiffrée avec une clé dérivée du secret de groupe : le relais
/// qui la stocke ne peut ni la lire, ni en fabriquer une fausse.
class DirectoryCard {
  final String name;
  final Uint8List signPublicKey;

  /// Vrai = « j'ai quitté le groupe » : les autres me retirent de leur liste.
  final bool left;
  const DirectoryCard(this.name, this.signPublicKey, {this.left = false});

  static List<int> _signed(
          String groupId, String name, bool left, List<int> pub) =>
      [...utf8.encode('fl-dir-v1|$groupId|$name|${left ? 1 : 0}|'), ...pub];

  /// Fabrique la fiche chiffrée de [me] pour [group].
  static Future<Uint8List> seal({
    required Identity me,
    required Group group,
    required String name,
    bool left = false,
  }) async {
    final sig = await Signing.sign(
        _signed(group.groupId, name, left, me.signPublicKey), me);
    final clear = utf8.encode(json.encode({
      'n': name,
      'p': base64.encode(me.signPublicKey),
      if (left) 'x': true,
      's': base64.encode(sig),
    }));
    return Aead.encrypt(clear, (await group.keys()).directory);
  }

  /// Ouvre une fiche reçue du relais. Renvoie `null` si elle n'est pas
  /// déchiffrable avec la clé du groupe, mal formée, ou mal signée.
  static Future<DirectoryCard?> open(Uint8List blob, Group group) async {
    try {
      if (blob.length < 28) return null;
      final clear = await Aead.decrypt(blob, (await group.keys()).directory);
      final m = json.decode(utf8.decode(clear)) as Map<String, dynamic>;
      final name = m['n'] as String;
      final pub = base64.decode(m['p'] as String);
      final left = m['x'] == true;
      final sig = base64.decode(m['s'] as String);
      if (pub.length != 32) return null;
      final ok = await Signing.verify(
          _signed(group.groupId, name, left, pub), sig, pub);
      return ok ? DirectoryCard(name, pub, left: left) : null;
    } catch (_) {
      return null;
    }
  }
}
