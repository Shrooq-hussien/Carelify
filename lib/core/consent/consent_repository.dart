import 'package:shared_preferences/shared_preferences.dart';

/// Itemized, explicit consent (SRS FR-ONB-002, FR-CON-002, NFR-PRIV-003).
///
/// Every item defaults to OFF: consent must be an active choice, not a
/// pre-ticked box. Each change is timestamped so it can be audited and, later,
/// synced to the backend's ConsentRecord table.
class ConsentRepository {
  ConsentRepository._();

  static const String dataStorage = 'consent_data_storage_v1';
  static const String ai = 'consent_ai_v1';
  static const String clinician = 'consent_clinician_v1';

  static Future<bool> get(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? false;
  }

  static Future<void> set(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    await prefs.setString('${key}_at', DateTime.now().toIso8601String());
  }
}
