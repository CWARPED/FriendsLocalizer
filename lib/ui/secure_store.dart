import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app/log.dart';
import 'prefs_store.dart';
import 'store.dart';

/// Clés sensibles : ma clé privée et les secrets de groupe.
const Set<String> kSensitiveKeys = {'identity.bytes', 'groups.json'};

/// Store de production. Sur mobile, les clés sensibles vont dans le coffre du
/// système (Android Keystore / Trousseau iOS) au lieu d'un fichier de
/// préférences lisible ; le reste (réglages) reste en préférences.
///
/// Les valeurs sensibles sont lues une fois à l'ouverture (le coffre est
/// asynchrone, [Store.getString] est synchrone).
class SecureStore implements Store {
  final Store _plain;
  final FlutterSecureStorage _secure;
  final Map<String, String> _cache;
  SecureStore._(this._plain, this._secure, this._cache);

  @override
  String? getString(String key) =>
      kSensitiveKeys.contains(key) ? _cache[key] : _plain.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    if (!kSensitiveKeys.contains(key)) return _plain.setString(key, value);
    _cache[key] = value;
    try {
      await _secure.write(key: key, value: value);
    } catch (e) {
      // Coffre indisponible : mieux vaut garder la donnée en préférences que
      // la perdre (elle sera re-migrée à la prochaine ouverture).
      logWarn('écriture du coffre ($key)', e);
      await _plain.setString(key, value);
    }
  }

  /// Seules les préférences se relisent : les clés sensibles ne changent que
  /// par l'écran, qui prévient le service de tout recharger.
  @override
  Future<void> reload() => _plain.reload();
}

/// Ouvre le store de l'app. [migrate] : déplacer vers le coffre les clés
/// encore stockées en clair par une ancienne version (à l'écran uniquement ;
/// le service d'arrière-plan se contente de lire).
Future<Store> openStore(SharedPreferences prefs, {bool migrate = true}) async {
  final plain = PrefsStore(prefs);
  if (!Platform.isAndroid && !Platform.isIOS) return plain;
  try {
    const secure = FlutterSecureStorage();
    final cache = <String, String>{};
    for (final key in kSensitiveKeys) {
      var value = await secure.read(key: key);
      final old = plain.getString(key);
      if (old != null && (value == null || !migrate)) {
        // Valeur en clair : soit jamais migrée, soit écrite en secours.
        value = old;
      }
      if (old != null && migrate) {
        await secure.write(key: key, value: old);
        if (await secure.read(key: key) == old) {
          value = old;
          await prefs.remove(key); // migration vérifiée : on efface le clair
        }
      }
      if (value != null) cache[key] = value;
    }
    return SecureStore._(plain, secure, cache);
  } catch (e) {
    logWarn('coffre indisponible, repli sur les préférences', e);
    return plain;
  }
}
