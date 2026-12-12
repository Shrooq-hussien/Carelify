// Pure-Dart helpers for the progress dashboard (SRS FR-PRG-001..003,
// Handbook Ch. 8.3: look at the TREND, not a single number).
//
// Deliberately descriptive only: these functions report what changed. They do
// not say whether someone is "better" or "worse" in clinical terms.

import '../clinical/instruments.dart';

/// Takes records ordered NEWEST FIRST and returns the last [n] ordered
/// OLDEST FIRST (the order a chart draws them).
List<T> lastNOldestFirst<T>(List<T> newestFirst, int n) {
  final take = newestFirst.length > n
      ? newestFirst.sublist(0, n)
      : List<T>.of(newestFirst);
  return take.reversed.toList();
}

/// newest - previous, for values ordered NEWEST FIRST. Null if fewer than 2.
int? changeSinceLast(List<int> newestFirst) {
  if (newestFirst.length < 2) return null;
  return newestFirst[0] - newestFirst[1];
}

double? average(Iterable<num> values) {
  var sum = 0.0;
  var count = 0;
  for (final v in values) {
    sum += v;
    count++;
  }
  return count == 0 ? null : sum / count;
}

/// Home screen mood index: 0 = Great ... 4 = Heavy. Charts want
/// "higher = better", so flip it. Out-of-range values are clamped.
int moodLevel(int moodIndex) {
  if (moodIndex < 0) return 4;
  if (moodIndex > 4) return 0;
  return 4 - moodIndex;
}

/// Reads a band back from the name stored by AssessmentRecord.toJson().
SeverityBand? bandFromName(String? name) {
  for (final b in SeverityBand.values) {
    if (b.name == name) return b;
  }
  return null;
}
