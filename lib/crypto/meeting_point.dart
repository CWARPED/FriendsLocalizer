import 'dart:convert';
import 'dart:typed_data';
import 'aead.dart';
import 'group.dart';
import 'identity.dart';
import 'signing.dart';

/// Longueur maximale du nom d'un rendez-vous (caractères).
const int kMeetingLabelMax = 24;

/// Rendez-vous d'un groupe : « on se retrouve ICI ». Un seul par groupe ; le
/// plus récent remplace l'ancien.
///
/// Comme une fiche d'annuaire, il est signé par celui qui le pose puis chiffré
/// avec une clé dérivée du secret de groupe : le relais qui le garde ne peut ni
/// lire l'endroit, ni en fabriquer un faux. Aucune position en clair ne sort
/// du téléphone.
class MeetingPoint {
  final double latitude;
  final double longitude;

  /// Nom libre (« Tente », « Voiture »…), éventuellement vide.
  final String label;

  /// Instant de la pose (ms depuis 1970) : départage deux rendez-vous.
  final int timestampMs;

  /// Vrai = « rendez-vous retiré » : il remplace le précédent par rien.
  final bool cleared;

  /// Clé publique de celui qui l'a posé (ou retiré).
  final Uint8List signPublicKey;

  const MeetingPoint({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.timestampMs,
    required this.signPublicKey,
    this.cleared = false,
  });

  static String _clip(String label) {
    final runes = label.trim().runes.toList();
    return runes.length <= kMeetingLabelMax
        ? String.fromCharCodes(runes)
        : String.fromCharCodes(runes.take(kMeetingLabelMax));
  }

  static List<int> _signed(String groupId, double lat, double lon,
      String label, int ts, bool cleared, List<int> pub) {
    final coords = ByteData(16)
      ..setFloat64(0, lat, Endian.big)
      ..setFloat64(8, lon, Endian.big);
    return [
      ...utf8.encode('fl-rdv-v1|$groupId|$ts|${cleared ? 1 : 0}|'),
      ...coords.buffer.asUint8List(),
      ...pub,
      ...utf8.encode(label),
    ];
  }

  /// Fabrique le rendez-vous chiffré posé par [me] pour [group].
  static Future<Uint8List> seal({
    required Identity me,
    required Group group,
    required double latitude,
    required double longitude,
    required String label,
    required int timestampMs,
    bool cleared = false,
  }) async {
    final name = _clip(label);
    final sig = await Signing.sign(
        _signed(group.groupId, latitude, longitude, name, timestampMs,
            cleared, me.signPublicKey),
        me);
    final clear = utf8.encode(json.encode({
      't': 'rdv',
      'la': latitude,
      'lo': longitude,
      'l': name,
      'ts': timestampMs,
      if (cleared) 'x': true,
      'p': base64.encode(me.signPublicKey),
      's': base64.encode(sig),
    }));
    return Aead.encrypt(clear, (await group.keys()).directory);
  }

  /// Ouvre un rendez-vous reçu (relais ou message du groupe). Renvoie `null`
  /// s'il n'est pas déchiffrable avec la clé du groupe, mal formé, mal signé,
  /// ou si ce n'est pas un rendez-vous.
  static Future<MeetingPoint?> open(Uint8List blob, Group group) async {
    try {
      if (blob.length < 28) return null;
      final clear = await Aead.decrypt(blob, (await group.keys()).directory);
      final m = json.decode(utf8.decode(clear)) as Map<String, dynamic>;
      if (m['t'] != 'rdv') return null;
      final lat = (m['la'] as num).toDouble();
      final lon = (m['lo'] as num).toDouble();
      final label = m['l'] as String;
      final ts = (m['ts'] as num).toInt();
      final cleared = m['x'] == true;
      final pub = base64.decode(m['p'] as String);
      final sig = base64.decode(m['s'] as String);
      if (pub.length != 32) return null;
      if (!(lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180)) return null;
      if (label.runes.length > kMeetingLabelMax) return null;
      final ok = await Signing.verify(
          _signed(group.groupId, lat, lon, label, ts, cleared, pub), sig, pub);
      return ok
          ? MeetingPoint(
              latitude: lat,
              longitude: lon,
              label: label,
              timestampMs: ts,
              signPublicKey: pub,
              cleared: cleared)
          : null;
    } catch (_) {
      return null;
    }
  }
}
