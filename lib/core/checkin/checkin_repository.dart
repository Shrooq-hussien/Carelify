import '../storage/encrypted_prefs.dart';
import 'streak.dart';

/// Daily check-ins (SRS FR-CHK-001). Mood + sleep hours + optional note are
/// now actually stored (the prototype only saved a "done" flag), encrypted on
/// the device. Swap the bodies for API calls when the backend exists.
class CheckInRepository {
  CheckInRepository._();
  static const String _key = 'checkins_v1';

  static Future<List<Map<String, dynamic>>> all() => EncryptedPrefs.readList(_key);

  /// One check-in per calendar day: saving again replaces today's entry.
  static Future<void> save({
    required int mood,
    required int sleepHours,
    String note = '',
  }) async {
    final list = await all();
    final today = dateKey(DateTime.now());
    list.removeWhere((e) => e['date'] == today);
    list.insert(0, {
      'date': today,
      'ts': DateTime.now().toIso8601String(),
      'mood': mood,
      'sleepHours': sleepHours,
      'note': note,
    });
    await EncryptedPrefs.writeList(_key, list);
  }

  static Future<bool> doneToday() async {
    final today = dateKey(DateTime.now());
    return (await all()).any((e) => e['date'] == today);
  }

  static Future<int> streak() async {
    final list = await all();
    return computeStreak(
      list.map((e) => (e['date'] ?? '').toString()),
      DateTime.now(),
    );
  }
}
