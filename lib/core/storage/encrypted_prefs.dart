import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'secure_vault.dart';

/// Stores a JSON list of maps under a SharedPreferences key, encrypted.
///
/// Reading a value saved by an older build (plain JSON) still works, and is
/// transparently re-saved in encrypted form (migration).
///
/// When the backend arrives, replace the body of these methods with API calls
/// but keep the signatures, so no screen has to change.
class EncryptedPrefs {
  EncryptedPrefs._();

  static Future<List<Map<String, dynamic>>> readList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];

    String? json;
    var needsMigration = false;
    if (raw.startsWith(SecureVault.payloadPrefix)) {
      json = await SecureVault.instance.decryptString(raw);
    } else {
      json = raw; // legacy plain JSON
      needsMigration = true;
    }
    if (json == null) return <Map<String, dynamic>>[];

    final out = <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(json);
      if (decoded is List) {
        for (final e in decoded) {
          if (e is Map) out.add(Map<String, dynamic>.from(e));
        }
      }
    } catch (_) {
      return <Map<String, dynamic>>[];
    }

    if (needsMigration) {
      await writeList(key, out);
    }
    return out;
  }

  static Future<void> writeList(String key, List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encrypted = await SecureVault.instance.encryptString(jsonEncode(items));
    await prefs.setString(key, encrypted);
  }
}
