import 'package:flutter_test/flutter_test.dart';
import 'package:carelify/core/analytics/trend.dart';
import 'package:carelify/core/checkin/streak.dart';
import 'package:carelify/core/clinical/instruments.dart';
import 'package:carelify/core/clinical/risk_detector.dart';

void main() {
  group('PHQ-9 scoring (Handbook Ch. 1.2 / 8.2)', () {
    test('band boundaries', () {
      expect(Phq9.bandFor(0), SeverityBand.minimal);
      expect(Phq9.bandFor(4), SeverityBand.minimal);
      expect(Phq9.bandFor(5), SeverityBand.mild);
      expect(Phq9.bandFor(9), SeverityBand.mild);
      expect(Phq9.bandFor(10), SeverityBand.moderate);
      expect(Phq9.bandFor(14), SeverityBand.moderate);
      expect(Phq9.bandFor(15), SeverityBand.moderatelySevere);
      expect(Phq9.bandFor(19), SeverityBand.moderatelySevere);
      expect(Phq9.bandFor(20), SeverityBand.severe);
      expect(Phq9.bandFor(27), SeverityBand.severe);
    });

    test('total is the plain sum', () {
      final r = Phq9.score([1, 2, 3, 0, 1, 2, 3, 0, 1]);
      expect(r.total, 13);
      expect(r.band, SeverityBand.moderate);
    });

    test('safety item is evaluated separately from the total', () {
      // Low total but item 9 positive: must still be flagged.
      final r = [0, 0, 0, 0, 0, 0, 0, 0, 1];
      expect(Phq9.score(r).band, SeverityBand.minimal);
      expect(Phq9.safetyItemPositive(r), isTrue);
      expect(Phq9.safetyItemPositive([3, 3, 3, 3, 3, 3, 3, 3, 0]), isFalse);
    });

    test('rejects invalid input', () {
      expect(() => Phq9.score([1, 2]), throwsArgumentError);
      expect(() => Phq9.score([0, 0, 0, 0, 0, 0, 0, 0, 4]), throwsRangeError);
      expect(() => Phq9.bandFor(28), throwsRangeError);
    });
  });

  group('GAD-7 scoring', () {
    test('band boundaries', () {
      expect(Gad7.bandFor(4), SeverityBand.minimal);
      expect(Gad7.bandFor(5), SeverityBand.mild);
      expect(Gad7.bandFor(10), SeverityBand.moderate);
      expect(Gad7.bandFor(15), SeverityBand.severe);
      expect(Gad7.bandFor(21), SeverityBand.severe);
    });

    test('official stem wording', () {
      expect(Gad7.stemEn,
          'Over the last 2 weeks, how often have you been bothered by the following problems?');
      expect(Phq9.stemEn,
          'Over the last 2 weeks, how often have you been bothered by any of the following problems?');
    });

    test('sum and item count', () {
      expect(Gad7.score([3, 3, 3, 3, 3, 3, 3]).total, 21);
      expect(Gad7.items.length, 7);
      expect(Phq9.items.length, 9);
      expect(() => Gad7.score([1, 1]), throwsArgumentError);
    });
  });

  group('instrument wording (checked against the official forms)', () {
    test('PHQ-9 items 7-9 and functional question', () {
      expect(Phq9.items[6].en,
          'Trouble concentrating on things, such as reading the newspaper or watching television');
      expect(Phq9.items[8].en,
          'Thoughts that you would be better off dead or of hurting yourself in some way');
      expect(FunctionalImpact.options.length, 4);
      expect(FunctionalImpact.options.first.en, 'Not difficult at all');
    });
  });

  group('RiskDetector', () {
    bool hit(String t) => RiskDetector.assess(t) == RiskLevel.possible;

    test('flags clear English statements', () {
      expect(hit('I want to die'), isTrue);
      expect(hit("I'm thinking about suicide"), isTrue);
      expect(hit('I want to kill myself'), isTrue);
      expect(hit("I don't want to live anymore"), isTrue);
      expect(hit('I keep wanting to hurt myself'), isTrue);
    });

    test('flags clear Arabic statements', () {
      expect(hit('عايز اموت'), isTrue);
      expect(hit('نفسي أموت'), isTrue);
      expect(hit('مش عايز اعيش'), isTrue);
      expect(hit('بفكر في الانتحار'), isTrue);
      expect(hit('عايزة أقتل نفسي'), isTrue);
    });

    test('does not flag negated or ordinary text', () {
      expect(hit("I don't want to die"), isFalse);
      expect(hit('I want to live a better life'), isFalse);
      expect(hit('I had a long tiring day'), isFalse);
      expect(hit('انا تعبان النهاردة'), isFalse);
      expect(hit(''), isFalse);
    });

    test('ignores common idioms', () {
      expect(hit("I'm dying of laughter"), isFalse);
      expect(hit('هموت من الضحك'), isFalse);
    });
  });

  group('streak', () {
    final today = DateTime(2026, 12, 10);
    test('counts consecutive days ending today', () {
      expect(computeStreak(['2026-12-10', '2026-12-09', '2026-12-08'], today), 3);
    });
    test('stays alive when only yesterday is done', () {
      expect(computeStreak(['2026-12-09', '2026-12-08'], today), 2);
    });
    test('breaks on a gap', () {
      expect(computeStreak(['2026-12-10', '2026-12-08'], today), 1);
      expect(computeStreak(['2026-12-07'], today), 0);
      expect(computeStreak([], today), 0);
    });
    test('works across month boundary', () {
      expect(computeStreak(['2026-12-01', '2026-11-30'], DateTime(2026, 12, 1)), 2);
    });
  });

  group('dashboard trend helpers', () {
    test('lastNOldestFirst reverses and truncates', () {
      expect(lastNOldestFirst([5, 4, 3, 2, 1], 3), [3, 4, 5]);
      expect(lastNOldestFirst([2, 1], 14), [1, 2]);
      expect(lastNOldestFirst(<int>[], 5), <int>[]);
    });
    test('changeSinceLast is newest minus previous', () {
      expect(changeSinceLast([12, 15, 9]), -3);
      expect(changeSinceLast([8, 8]), 0);
      expect(changeSinceLast([8]), null);
      expect(changeSinceLast([]), null);
    });
    test('average', () {
      expect(average([6, 7, 8]), 7.0);
      expect(average(<int>[]), null);
    });
    test('moodLevel flips so higher is better', () {
      expect(moodLevel(0), 4);
      expect(moodLevel(4), 0);
      expect(moodLevel(1), 3);
      expect(moodLevel(9), 0);
      expect(moodLevel(-2), 4);
    });
    test('bandFromName round-trips every band', () {
      for (final b in SeverityBand.values) {
        expect(bandFromName(b.name), b);
      }
      expect(bandFromName('nonsense'), null);
      expect(bandFromName(null), null);
    });
  });
}
