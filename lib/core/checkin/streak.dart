// Pure-Dart helpers for daily check-in streaks (SRS FR-CHK).

/// Local calendar date key, e.g. 2026-12-09.
String dateKey(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

/// Number of consecutive days with a check-in, ending today. If today has no
/// check-in yet, the streak is still alive when yesterday has one.
int computeStreak(Iterable<String> checkInDateKeys, DateTime today) {
  final days = checkInDateKeys.toSet();
  var cursor = DateTime(today.year, today.month, today.day);
  if (!days.contains(dateKey(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
    // Use calendar arithmetic that is safe across DST changes.
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
  }
  var streak = 0;
  while (days.contains(dateKey(cursor))) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}
