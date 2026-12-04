import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verrouillage par code PIN (dérivation itérée + salée) et biométrie.
///
/// Le PIN protège l'accès à l'interface ; il ne chiffre pas la base SQLite.
class SecurityService {
  SecurityService(this._prefs);
  final SharedPreferences _prefs;
  final _auth = LocalAuthentication();

  static const _kHash = 'pin_hash'; // ancien format (SHA-256), migré à la volée
  static const _kHashV2 = 'pin_hash_v2';
  static const _kSalt = 'pin_salt';
  static const _kBio = 'pin_biometric';
  static const _iterations = 20000;
  static const _v2Prefix = 'v2\$';

  bool get hasPin => _prefs.getString(_kHashV2) != null || _prefs.getString(_kHash) != null;
  bool get biometricEnabled => _prefs.getBool(_kBio) ?? false;

  static List<int> _pbkdf2(String pin, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(pin));
    final block = <int>[...salt, 0, 0, 0, 1];
    var u = hmac.convert(block).bytes;
    final result = List<int>.from(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return result;
  }

  static String _hashV2(String pin, String salt) =>
      '$_v2Prefix${base64Url.encode(_pbkdf2(pin, utf8.encode(salt), _iterations))}';

  static String _legacyHash(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String _newSalt() {
    final rnd = Random.secure();
    return base64Url.encode(List<int>.generate(16, (_) => rnd.nextInt(256)));
  }

  Future<void> setPin(String pin) async {
    final salt = _newSalt();
    await _prefs.setString(_kSalt, salt);
    await _prefs.setString(_kHashV2, _hashV2(pin, salt));
    await _prefs.remove(_kHash);
  }

  /// Renvoie false s'il n'y a aucun code : un déverrouillage sans code
  /// configuré ne doit jamais être considéré comme réussi ici.
  Future<bool> verifyPin(String pin) async {
    final salt = _prefs.getString(_kSalt);
    final v2 = _prefs.getString(_kHashV2);
    if (salt == null) return false;
    if (v2 != null) {
      return _constantTimeEquals(_hashV2(pin, salt), v2);
    }
    final legacy = _prefs.getString(_kHash);
    if (legacy == null) return false;
    if (!_constantTimeEquals(_legacyHash(pin, salt), legacy)) return false;
    // Migration transparente vers le format itéré.
    await _prefs.setString(_kHashV2, _hashV2(pin, salt));
    await _prefs.remove(_kHash);
    return true;
  }

  Future<void> removePin() async {
    await _prefs.remove(_kHash);
    await _prefs.remove(_kHashV2);
    await _prefs.remove(_kSalt);
    await _prefs.remove(_kBio);
  }

  Future<void> setBiometric(bool value) => _prefs.setBool(_kBio, value);

  Future<bool> canUseBiometrics() async {
    try {
      return await _auth.canCheckBiometrics && await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateBiometric() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Déverrouillez ReçuFacile CI',
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }
}
