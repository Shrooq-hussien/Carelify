import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Protects sensitive local data (SRS NFR-SEC-002, NFR-SEC-003).
///
///  * Journal password is stored as a salted, iterated HMAC-SHA256 hash,
///    never as plain text.
///  * Sensitive JSON (journal entries, assessment results, check-ins, safety
///    events) is encrypted with AES-256-CBC + HMAC-SHA256 (encrypt-then-MAC).
///    The random data key lives in the platform keystore
///    (Android Keystore / iOS Keychain) via flutter_secure_storage.
///
/// KNOWN LIMITS (be honest in the project report):
///  * Voice recordings are still plain audio files in app storage.
///  * Iterated HMAC is a stop-gap. Prefer PBKDF2/Argon2 once the backend
///    owns authentication.
///  * This protects data at rest on the device; it is NOT a substitute for
///    server-side security once the backend exists.
class SecureVault {
  SecureVault._();
  static final SecureVault instance = SecureVault._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _kDataKey = 'carelify_data_key_v1';
  static const String _kPwSalt = 'carelify_journal_pw_salt_v1';
  static const String _kPwHash = 'carelify_journal_pw_hash_v1';
  static const String _legacyPlainPwKey = 'journal_password_value_v1';
  static const String payloadPrefix = 'enc1:';
  static const int _pwIterations = 10000;

  // ---------- random / helpers ----------

  Uint8List _randomBytes(int n) {
    final r = Random.secure();
    return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  Future<Uint8List> _masterKey() async {
    var b64 = await _storage.read(key: _kDataKey);
    if (b64 == null || b64.isEmpty) {
      b64 = base64Encode(_randomBytes(32));
      await _storage.write(key: _kDataKey, value: b64);
    }
    return Uint8List.fromList(base64Decode(b64));
  }

  List<int> _subKey(Uint8List master, String label) =>
      sha256.convert([...master, ...utf8.encode(label)]).bytes;

  // ---------- encrypt / decrypt ----------

  Future<String> encryptString(String plain) async {
    final master = await _masterKey();
    final key = enc.Key(Uint8List.fromList(_subKey(master, 'enc')));
    final macKey = _subKey(master, 'mac');
    final iv = enc.IV(_randomBytes(16));

    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final cipher = encrypter.encryptBytes(utf8.encode(plain), iv: iv).bytes;

    final mac = Hmac(sha256, macKey).convert([...iv.bytes, ...cipher]).bytes;
    return '$payloadPrefix${base64Encode(iv.bytes)}.${base64Encode(cipher)}.${base64Encode(mac)}';
  }

  /// Returns null if the payload is not ours, was tampered with, or the key
  /// is gone.
  Future<String?> decryptString(String payload) async {
    if (!payload.startsWith(payloadPrefix)) return null;
    try {
      final parts = payload.substring(payloadPrefix.length).split('.');
      if (parts.length != 3) return null;
      final ivBytes = base64Decode(parts[0]);
      final cipher = base64Decode(parts[1]);
      final mac = base64Decode(parts[2]);

      final master = await _masterKey();
      final macKey = _subKey(master, 'mac');
      final expected = Hmac(sha256, macKey).convert([...ivBytes, ...cipher]).bytes;
      if (!_constantTimeEquals(mac, expected)) return null;

      final key = enc.Key(Uint8List.fromList(_subKey(master, 'enc')));
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
      final plain = encrypter.decryptBytes(
        enc.Encrypted(Uint8List.fromList(cipher)),
        iv: enc.IV(Uint8List.fromList(ivBytes)),
      );
      return utf8.decode(plain);
    } catch (_) {
      return null;
    }
  }

  // ---------- journal password ----------

  List<int> _derive(String password, List<int> salt) {
    final pw = utf8.encode(password);
    var h = Hmac(sha256, salt).convert(pw).bytes;
    for (var i = 0; i < _pwIterations; i++) {
      h = Hmac(sha256, salt).convert([...h, ...pw]).bytes;
    }
    return h;
  }

  Future<bool> hasPassword() async {
    final h = await _storage.read(key: _kPwHash);
    return h != null && h.isNotEmpty;
  }

  Future<void> setPassword(String password) async {
    final salt = _randomBytes(16);
    await _storage.write(key: _kPwSalt, value: base64Encode(salt));
    await _storage.write(key: _kPwHash, value: base64Encode(_derive(password, salt)));
  }

  Future<bool> verifyPassword(String password) async {
    final saltB64 = await _storage.read(key: _kPwSalt);
    final hashB64 = await _storage.read(key: _kPwHash);
    if (saltB64 == null || hashB64 == null) return false;
    final candidate = _derive(password, base64Decode(saltB64));
    return _constantTimeEquals(candidate, base64Decode(hashB64));
  }

  Future<void> clearPassword() async {
    await _storage.delete(key: _kPwSalt);
    await _storage.delete(key: _kPwHash);
  }

  /// Older builds saved the password as plain text in SharedPreferences.
  /// Convert it to a hash and delete the plain copy.
  Future<void> migrateLegacyPassword() async {
    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(_legacyPlainPwKey);
    if (legacy == null || legacy.isEmpty) return;
    if (!await hasPassword()) {
      await setPassword(legacy);
    }
    await prefs.remove(_legacyPlainPwKey);
  }
}
