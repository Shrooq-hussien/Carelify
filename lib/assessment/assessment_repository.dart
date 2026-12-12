import 'package:shared_preferences/shared_preferences.dart';

import '../core/clinical/instruments.dart';
import '../core/storage/encrypted_prefs.dart';

/// One completed screening (SRS FR-SCR-001/002). Item-level answers are kept
/// so the safety item can always be reviewed on its own (FR-PRG-002).
///
/// Stored encrypted on the device for now. When the backend exists, replace
/// the body of [AssessmentRepository.save]/[history] with API calls; screens
/// do not need to change.
class AssessmentRecord {
  final String dateIso;
  final List<int> phq9;
  final List<int> gad7;
  final String sleep;
  final String safetyAnswer;

  /// Unscored functional-impact answers (0-3), null if not asked.
  final int? phq9Function;
  final int? gad7Function;
  final int phq9Total;
  final int gad7Total;
  final SeverityBand phq9Band;
  final SeverityBand gad7Band;
  final bool safetyFlag;

  const AssessmentRecord({
    required this.dateIso,
    required this.phq9,
    required this.gad7,
    required this.sleep,
    required this.safetyAnswer,
    this.phq9Function,
    this.gad7Function,
    required this.phq9Total,
    required this.gad7Total,
    required this.phq9Band,
    required this.gad7Band,
    required this.safetyFlag,
  });

  /// Builds a record from raw answers, doing all scoring in one place.
  factory AssessmentRecord.fromAnswers({
    required List<int> phq9,
    required List<int> gad7,
    required String sleep,
    required String safetyAnswer,
    int? phq9Function,
    int? gad7Function,
    DateTime? now,
  }) {
    final p = Phq9.score(phq9);
    final g = Gad7.score(gad7);
    final flag = Phq9.safetyItemPositive(phq9) ||
        safetyAnswer == 'often' ||
        safetyAnswer == 'unsafe';
    return AssessmentRecord(
      dateIso: (now ?? DateTime.now()).toIso8601String(),
      phq9: phq9,
      gad7: gad7,
      sleep: sleep,
      safetyAnswer: safetyAnswer,
      phq9Function: phq9Function,
      gad7Function: gad7Function,
      phq9Total: p.total,
      gad7Total: g.total,
      phq9Band: p.band,
      gad7Band: g.band,
      safetyFlag: flag,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateIso': dateIso,
        'phq9': phq9,
        'gad7': gad7,
        'sleep': sleep,
        'safetyAnswer': safetyAnswer,
        'phq9Function': phq9Function,
        'gad7Function': gad7Function,
        'phq9Total': phq9Total,
        'gad7Total': gad7Total,
        'phq9Band': phq9Band.name,
        'gad7Band': gad7Band.name,
        'safetyFlag': safetyFlag,
      };
}

class AssessmentRepository {
  AssessmentRepository._();
  static const String _key = 'assessment_results_v1';

  /// Saves the record and marks the assessment as completed for the rest of
  /// the app (home card, journal/activity gates).
  static Future<void> save(AssessmentRecord record) async {
    final list = await EncryptedPrefs.readList(_key);
    list.insert(0, record.toJson());
    await EncryptedPrefs.writeList(_key, list);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasCompletedAssessment', true);
    await prefs.setBool('assessment_quiz_completed_v1', true);
    await prefs.setBool('quiz_completed', true);
  }

  /// Newest first. Used later by the dashboard (FR-PRG-001).
  static Future<List<Map<String, dynamic>>> history() =>
      EncryptedPrefs.readList(_key);
}
