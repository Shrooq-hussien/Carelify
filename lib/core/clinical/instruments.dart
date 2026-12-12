// PHQ-9 and GAD-7 definitions + scoring.
//
// Pure Dart on purpose (no Flutter imports) so it is unit-testable and can be
// reused by the backend team's reference implementation.
//
// Source of truth: Carelify Clinical Handbook Ch. 1.2 and 8.2; SRS FR-SCR-001.
//
// LICENSING (SRS FR-SCR-005 / NFR-COMP-002): the PHQ-9 and GAD-7 were developed
// by Spitzer, Williams, Kroenke et al. and are published as free to reproduce,
// translate and distribute. Confirm and RECORD this before the real-user pilot.
//
// TODO(clinical): The Arabic wording below is a working translation written for
// development. Before any real user sees it, replace it with a validated Arabic
// version approved by the clinical advisor.

class ResponseOption {
  final int value;
  final String en;
  final String ar;
  const ResponseOption(this.value, this.en, this.ar);
}

class InstrumentItem {
  final String en;
  final String ar;
  const InstrumentItem(this.en, this.ar);
}

const List<ResponseOption> frequencyOptions = [
  ResponseOption(0, 'Not at all', 'على الإطلاق'),
  ResponseOption(1, 'Several days', 'عدة أيام'),
  ResponseOption(2, 'More than half the days', 'أكثر من نصف الأيام'),
  ResponseOption(3, 'Nearly every day', 'تقريباً كل يوم'),
];

/// The final, UNSCORED question on both the PHQ-9 and the GAD-7: how much the
/// problems affect work, home and relationships. It is kept for the clinician
/// summary and is NOT added to the total.
class FunctionalImpact {
  FunctionalImpact._();

  static const String phq9En =
      'If you checked off any problems, how difficult have these problems made it for you to do your work, take care of things at home, or get along with other people?';
  static const String phq9Ar =
      'إذا كانت لديك أي من هذه المشكلات، فما مدى صعوبة أن تجعل هذه المشكلات قيامك بعملك أو رعاية شؤونك في المنزل أو التعامل مع الآخرين؟';
  static const String gad7En =
      'If you checked any problems, how difficult have they made it for you to do your work, take care of things at home, or get along with other people?';
  static const String gad7Ar = phq9Ar;

  static const List<ResponseOption> options = [
    ResponseOption(0, 'Not difficult at all', 'ليست صعبة على الإطلاق'),
    ResponseOption(1, 'Somewhat difficult', 'صعبة نوعاً ما'),
    ResponseOption(2, 'Very difficult', 'صعبة جداً'),
    ResponseOption(3, 'Extremely difficult', 'صعبة للغاية'),
  ];
}

enum SeverityBand { minimal, mild, moderate, moderatelySevere, severe }

class ScoreResult {
  final int total;
  final SeverityBand band;
  const ScoreResult(this.total, this.band);
}

class Phq9 {
  Phq9._();
  static const int itemCount = 9;
  static const int maxScore = 27;
  // Official stem: "...bothered by any of the following problems?"
  static const String stemEn =
      'Over the last 2 weeks, how often have you been bothered by any of the following problems?';
  static const String stemAr =
      'خلال الأسبوعين الماضيين، كم مرة أزعجتك أي من المشكلات التالية؟';

  /// Index of the self-harm / death-thoughts item (the 9th item).
  static const int safetyItemIndex = 8;

  static const List<InstrumentItem> items = [
    InstrumentItem('Little interest or pleasure in doing things',
        'قلة الاهتمام أو الاستمتاع بالقيام بالأشياء'),
    InstrumentItem('Feeling down, depressed, or hopeless',
        'الشعور بالإحباط أو الاكتئاب أو اليأس'),
    InstrumentItem('Trouble falling or staying asleep, or sleeping too much',
        'صعوبة في النوم أو الاستمرار فيه، أو النوم أكثر من اللازم'),
    InstrumentItem('Feeling tired or having little energy',
        'الشعور بالتعب أو قلة الطاقة'),
    InstrumentItem('Poor appetite or overeating',
        'ضعف الشهية أو الإفراط في الأكل'),
    InstrumentItem(
        'Feeling bad about yourself \u2014 or that you are a failure or have let yourself or your family down',
        'الشعور بالسوء تجاه نفسك، أو أنك فاشل، أو أنك خذلت نفسك أو أسرتك'),
    InstrumentItem(
        'Trouble concentrating on things, such as reading the newspaper or watching television',
        'صعوبة في التركيز على الأشياء، مثل قراءة الصحيفة أو مشاهدة التلفاز'),
    InstrumentItem(
        'Moving or speaking so slowly that other people could have noticed? Or the opposite \u2014 being so fidgety or restless that you have been moving around a lot more than usual',
        'التحرك أو التحدث ببطء شديد لدرجة أن الآخرين لاحظوا ذلك، أو العكس: التوتر والحركة الزائدة عن المعتاد'),
    InstrumentItem(
        'Thoughts that you would be better off dead or of hurting yourself in some way',
        'أفكار بأنك ستكون أفضل حالاً لو كنت ميتاً، أو أفكار بإيذاء نفسك بطريقة ما'),
  ];

  /// Handbook Ch. 1.2 / 8.2 bands: 0-4, 5-9, 10-14, 15-19, 20-27.
  static SeverityBand bandFor(int total) {
    if (total < 0 || total > maxScore) {
      throw RangeError('PHQ-9 total out of range: $total');
    }
    if (total <= 4) return SeverityBand.minimal;
    if (total <= 9) return SeverityBand.mild;
    if (total <= 14) return SeverityBand.moderate;
    if (total <= 19) return SeverityBand.moderatelySevere;
    return SeverityBand.severe;
  }

  static ScoreResult score(List<int> responses) {
    final total = _sum(responses, itemCount, 'PHQ-9');
    return ScoreResult(total, bandFor(total));
  }

  /// Item 9 is reviewed on its own and is NEVER averaged into the total
  /// (Handbook Ch. 8.3, SRS FR-PRG-002). Any answer above 0 is positive.
  static bool safetyItemPositive(List<int> responses) {
    _sum(responses, itemCount, 'PHQ-9');
    return responses[safetyItemIndex] > 0;
  }
}

class Gad7 {
  Gad7._();
  static const int itemCount = 7;
  static const int maxScore = 21;
  // Official stem: "...bothered by the following problems?"
  static const String stemEn =
      'Over the last 2 weeks, how often have you been bothered by the following problems?';
  static const String stemAr =
      'خلال الأسبوعين الماضيين، كم مرة أزعجتك المشكلات التالية؟';

  static const List<InstrumentItem> items = [
    InstrumentItem(
        'Feeling nervous, anxious, or on edge', 'الشعور بالعصبية أو القلق أو التوتر'),
    InstrumentItem('Not being able to stop or control worrying',
        'عدم القدرة على التوقف عن القلق أو السيطرة عليه'),
    InstrumentItem('Worrying too much about different things',
        'القلق الزائد بشأن أمور مختلفة'),
    InstrumentItem('Trouble relaxing', 'صعوبة في الاسترخاء'),
    InstrumentItem('Being so restless that it is hard to sit still',
        'الشعور بالتوتر لدرجة يصعب معها الجلوس بهدوء'),
    InstrumentItem(
        'Becoming easily annoyed or irritable', 'الانزعاج أو العصبية بسهولة'),
    InstrumentItem('Feeling afraid, as if something awful might happen',
        'الشعور بالخوف كأن شيئاً سيئاً قد يحدث'),
  ];

  /// Handbook Ch. 1.2 / 8.2 bands: 0-4, 5-9, 10-14, 15-21.
  static SeverityBand bandFor(int total) {
    if (total < 0 || total > maxScore) {
      throw RangeError('GAD-7 total out of range: $total');
    }
    if (total <= 4) return SeverityBand.minimal;
    if (total <= 9) return SeverityBand.mild;
    if (total <= 14) return SeverityBand.moderate;
    return SeverityBand.severe;
  }

  static ScoreResult score(List<int> responses) {
    final total = _sum(responses, itemCount, 'GAD-7');
    return ScoreResult(total, bandFor(total));
  }
}

int _sum(List<int> responses, int expected, String name) {
  if (responses.length != expected) {
    throw ArgumentError('$name needs $expected responses, got ${responses.length}');
  }
  var total = 0;
  for (final r in responses) {
    if (r < 0 || r > 3) {
      throw RangeError('$name response must be 0-3, got $r');
    }
    total += r;
  }
  return total;
}
