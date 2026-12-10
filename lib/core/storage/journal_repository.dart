import 'encrypted_prefs.dart';

/// Single place that knows how journal entries are stored.
class JournalRepository {
  JournalRepository._();
  static const String _key = 'journal_entries_list_v1';

  static Future<List<Map<String, dynamic>>> load() => EncryptedPrefs.readList(_key);

  static Future<void> save(List<Map<String, dynamic>> entries) =>
      EncryptedPrefs.writeList(_key, entries);
}
