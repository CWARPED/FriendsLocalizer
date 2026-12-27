import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

final RegExp _channelRe = RegExp(r'^[0-9a-f]{32}$');
final RegExp _tokenRe = RegExp(r'^[A-Za-z0-9_-]{20,64}$');
final RegExp _slotRe = RegExp(r'^[0-9a-f]{64}$');

/// Registre des canaux du relais. Un canal = un groupe, vu de l'extérieur :
/// un identifiant imprévisible + un jeton, tous deux dérivés du secret de groupe
/// côté téléphone. Le relais ne connaît ni le secret, ni les noms, ni les
/// positions : il garde seulement l'empreinte du jeton et des fiches chiffrées.
///
/// Premier arrivé = propriétaire : le premier jeton présenté pour un canal est
/// retenu (son empreinte), les suivants doivent être identiques.
///
/// Tout est borné (nombre de canaux, de fiches, taille) pour qu'un inconnu ne
/// puisse pas remplir la mémoire du relais.
class ChannelRegistry {
  final int Function() nowMs;
  final int maxChannels;
  final int maxCardsPerChannel;
  final int maxCardBytes;

  /// Un canal sans activité depuis ce délai peut être évincé si le registre
  /// est plein.
  final int idleEvictMs;

  final Map<String, _Channel> _channels = {};
  static final _sha = Sha256().toSync();

  ChannelRegistry({
    required this.nowMs,
    this.maxChannels = 5000,
    this.maxCardsPerChannel = 64,
    this.maxCardBytes = 1024,
    this.idleEvictMs = 24 * 3600 * 1000,
  });

  int get channelCount => _channels.length;

  static String _hash(String token) =>
      base64.encode(_sha.hashSync(utf8.encode(token)).bytes);

  static bool _constEq(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// Vrai si [token] donne accès à [channel] (l'enregistre au premier usage).
  bool authorize(String channel, String token) {
    if (!_channelRe.hasMatch(channel) || !_tokenRe.hasMatch(token)) {
      return false;
    }
    final h = _hash(token);
    final existing = _channels[channel];
    if (existing != null) {
      if (!_constEq(existing.tokenHash, h)) return false;
      existing.lastUsedMs = nowMs();
      return true;
    }
    if (_channels.length >= maxChannels && !_evictOneIdle()) return false;
    _channels[channel] = _Channel(h, nowMs());
    return true;
  }

  bool _evictOneIdle() {
    String? oldest;
    var oldestMs = nowMs() - idleEvictMs;
    _channels.forEach((id, c) {
      if (c.lastUsedMs <= oldestMs) {
        oldest = id;
        oldestMs = c.lastUsedMs;
      }
    });
    if (oldest == null) return false;
    _channels.remove(oldest);
    return true;
  }

  /// Dépose/remplace la fiche chiffrée [blob] à l'emplacement [slot].
  bool putCard(String channel, String token, String slot, Uint8List blob) {
    if (!_slotRe.hasMatch(slot)) return false;
    if (blob.isEmpty || blob.length > maxCardBytes) return false;
    if (!authorize(channel, token)) return false;
    final cards = _channels[channel]!.cards;
    if (!cards.containsKey(slot) && cards.length >= maxCardsPerChannel) {
      return false;
    }
    cards[slot] = blob;
    return true;
  }

  /// Fiches chiffrées du canal, ou `null` si l'accès est refusé.
  List<Uint8List>? cards(String channel, String token) {
    if (!authorize(channel, token)) return null;
    return _channels[channel]!.cards.values.toList();
  }

  bool removeCard(String channel, String token, String slot) {
    if (!authorize(channel, token)) return false;
    _channels[channel]!.cards.remove(slot);
    return true;
  }
}

class _Channel {
  final String tokenHash;
  int lastUsedMs;
  final Map<String, Uint8List> cards = {};
  _Channel(this.tokenHash, this.lastUsedMs);
}
