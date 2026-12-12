import 'package:flutter/material.dart';

import '../core/clinical/instruments.dart';
import '../core/clinical/severity_labels.dart';
import '../safety/safety_service.dart';
import 'assessment_repository.dart';

class AssessmentQuestion {
  final String id;
  final String questionEn;
  final String questionAr;
  final List<AssessmentOption> options;

  /// Small instruction line shown above the question (PHQ-9/GAD-7 stem).
  final String? stemEn;
  final String? stemAr;

  /// If set, this question is only asked when at least one of these answers
  /// is above 0 (the official wording is "If you checked off any problems").
  final List<String>? onlyIfAnyPositive;

  AssessmentQuestion({
    required this.id,
    required this.questionEn,
    required this.questionAr,
    required this.options,
    this.stemEn,
    this.stemAr,
    this.onlyIfAnyPositive,
  });
}

/// PHQ-9 (9 items) followed by GAD-7 (7 items), straight from the validated
/// instrument definitions (Handbook Ch. 8.2). Option ids are the 0-3 scores.
List<AssessmentQuestion> _scoredQuestions() {
  List<AssessmentOption> options() => [
        for (final o in frequencyOptions)
          AssessmentOption(id: '${o.value}', textEn: o.en, textAr: o.ar),
      ];
  List<AssessmentOption> functionOptions() => [
        for (final o in FunctionalImpact.options)
          AssessmentOption(id: '${o.value}', textEn: o.en, textAr: o.ar),
      ];
  return [
    for (var i = 0; i < Phq9.items.length; i++)
      AssessmentQuestion(
        id: 'phq9_${i + 1}',
        stemEn: Phq9.stemEn,
        stemAr: Phq9.stemAr,
        questionEn: Phq9.items[i].en,
        questionAr: Phq9.items[i].ar,
        options: options(),
      ),
    AssessmentQuestion(
      id: 'phq9_fn',
      questionEn: FunctionalImpact.phq9En,
      questionAr: FunctionalImpact.phq9Ar,
      options: functionOptions(),
      onlyIfAnyPositive: [for (var i = 1; i <= Phq9.itemCount; i++) 'phq9_$i'],
    ),
    for (var i = 0; i < Gad7.items.length; i++)
      AssessmentQuestion(
        id: 'gad7_${i + 1}',
        stemEn: Gad7.stemEn,
        stemAr: Gad7.stemAr,
        questionEn: Gad7.items[i].en,
        questionAr: Gad7.items[i].ar,
        options: options(),
      ),
    AssessmentQuestion(
      id: 'gad7_fn',
      questionEn: FunctionalImpact.gad7En,
      questionAr: FunctionalImpact.gad7Ar,
      options: functionOptions(),
      onlyIfAnyPositive: [for (var i = 1; i <= Gad7.itemCount; i++) 'gad7_$i'],
    ),
  ];
}

class AssessmentOption {
  final String id;
  final String textEn;
  final String textAr;
  final IconData? icon;
  final Color? iconColor;

  AssessmentOption({
    required this.id,
    required this.textEn,
    required this.textAr,
    this.icon,
    this.iconColor,
  });
}

class AssessmentQuestionsScreen extends StatefulWidget {
  final VoidCallback onBackToStart;
  final VoidCallback onComplete;

  const AssessmentQuestionsScreen({
    super.key,
    required this.onBackToStart,
    required this.onComplete,
  });

  @override
  State<AssessmentQuestionsScreen> createState() =>
      _AssessmentQuestionsScreenState();
}

class _AssessmentQuestionsScreenState extends State<AssessmentQuestionsScreen> {
  int _currentIndex = 0;
  final Map<String, String> _userAnswers = {};
  AssessmentRecord? _result;
  bool _saving = false;

  bool _skipped(AssessmentQuestion q) {
    final gate = q.onlyIfAnyPositive;
    if (gate == null) return false;
    return !gate.any((id) => (int.tryParse(_userAnswers[id] ?? '') ?? 0) > 0);
  }

  /// Functional-impact answer, ignoring a stale answer if the question is no
  /// longer applicable (user went back and changed everything to 0).
  int? _functionAnswer(String id) {
    final q = _questions.firstWhere((q) => q.id == id);
    if (_skipped(q)) return null;
    return int.tryParse(_userAnswers[id] ?? '');
  }

  /// Next question that should actually be shown, or -1 if there is none.
  int _nextIndex() {
    for (var i = _currentIndex + 1; i < _questions.length; i++) {
      if (!_skipped(_questions[i])) return i;
    }
    return -1;
  }

  int _prevIndex() {
    for (var i = _currentIndex - 1; i >= 0; i--) {
      if (!_skipped(_questions[i])) return i;
    }
    return -1;
  }

  /// Scores, saves, routes to the Safety Flow if needed, then shows results.
  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);

    final record = AssessmentRecord.fromAnswers(
      phq9: [for (var i = 1; i <= Phq9.itemCount; i++) int.parse(_userAnswers['phq9_$i']!)],
      gad7: [for (var i = 1; i <= Gad7.itemCount; i++) int.parse(_userAnswers['gad7_$i']!)],
      sleep: _userAnswers['sleep'] ?? '',
      safetyAnswer: _userAnswers['safety'] ?? '',
      phq9Function: _functionAnswer('phq9_fn'),
      gad7Function: _functionAnswer('gad7_fn'),
    );
    await AssessmentRepository.save(record);

    // Any positive safety signal, regardless of the total score (FR-SAF-002).
    if (record.safetyFlag) {
      await SafetyService.open(trigger: 'assessment');
    }

    if (!mounted) return;
    setState(() {
      _saving = false;
      _result = record;
    });
  }

  String _bandLabel(SeverityBand b, bool isAr) => bandLabel(b, isAr);

  /// Wording follows Handbook Ch. 1.1 / 10.2: a severity band and a
  /// recommendation, never a diagnosis.
  String _recommendation(AssessmentRecord r, bool isAr) {
    final worst = r.phq9Band.index > r.gad7Band.index ? r.phq9Band : r.gad7Band;
    switch (worst) {
      case SeverityBand.minimal:
      case SeverityBand.mild:
        return isAr
            ? 'إجاباتك تشير إلى مستوى منخفض من الأعراض. استمر في متابعة حالتك وجرّب الأنشطة والمذكرات.'
            : 'Your answers suggest a low level of symptoms. Keep tracking how you feel and try the activities and journal.';
      case SeverityBand.moderate:
        return isAr
            ? 'إجاباتك تشير إلى مستوى متوسط. أدوات الدعم الذاتي قد تساعد، ومن الجيد التفكير في التحدث مع مختص في الصحة النفسية، خاصة إذا استمر هذا لفترة أو أثّر على حياتك اليومية.'
            : 'Your answers suggest a moderate level. Self-help tools can help, and it is worth considering talking with a mental-health professional, especially if this has lasted a while or affects daily life.';
      case SeverityBand.moderatelySevere:
      case SeverityBand.severe:
        return isAr
            ? 'إجاباتك تشير إلى مستوى مرتفع من الضيق. ننصحك بالتحدث مع مختص في الصحة النفسية قريباً. الأدوات هنا قد تدعمك لكنها ليست بديلاً عن الرعاية المتخصصة.'
            : 'Your answers suggest a higher level of distress. We recommend speaking with a mental-health professional soon. The tools here can support you, but they are not a substitute for professional care.';
    }
  }

  Widget _scoreRow(String label, int total, int max, SeverityBand band, bool isAr) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Color(0xFF1B365D))),
                const SizedBox(height: 4),
                Text(_bandLabel(band, isAr),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF139A9A))),
              ],
            ),
          ),
          Text('$total / $max',
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildResult(BuildContext context, AssessmentRecord r, bool isAr) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ListView(
        children: [
          const SizedBox(height: 12),
          Text(
            isAr ? 'ملخص إجاباتك' : 'Your summary',
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1B365D)),
          ),
          const SizedBox(height: 6),
          Text(
            isAr
                ? 'هذا ملخص فحص أولي وليس تشخيصاً.'
                : 'This is a screening summary, not a diagnosis.',
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
          ),
          const SizedBox(height: 18),
          _scoreRow(isAr ? 'أعراض المزاج المنخفض' : 'Low mood symptoms',
              r.phq9Total, Phq9.maxScore, r.phq9Band, isAr),
          _scoreRow(isAr ? 'أعراض القلق' : 'Anxiety symptoms', r.gad7Total,
              Gad7.maxScore, r.gad7Band, isAr),
          const SizedBox(height: 4),
          Text(_recommendation(r, isAr),
              style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xFF334155))),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () => SafetyService.open(trigger: 'assessment_results'),
            icon: const Icon(Icons.favorite_border, color: Color(0xFF139A9A)),
            label: Text(
              isAr ? 'عرض خيارات الدعم' : 'See support options',
              style: const TextStyle(color: Color(0xFF139A9A), fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF139A9A),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              onPressed: widget.onComplete,
              child: Text(isAr ? 'متابعة' : 'Continue',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  late final List<AssessmentQuestion> _questions = [
    ..._scoredQuestions(),
    AssessmentQuestion(
      id: 'sleep',
      questionEn:
          'How would you describe your sleep over the past 2 weeks?',
      questionAr: 'كيف تصف جودة نومك خلال الأسبوعين الماضيين؟',
      options: [
        AssessmentOption(
          id: 'good_very',
          textEn: 'Very good',
          textAr: 'ممتاز جداً',
          icon: Icons.nightlight_round,
          iconColor: const Color(0xFF139A9A),
        ),
        AssessmentOption(
          id: 'good',
          textEn: 'Good',
          textAr: 'جيد',
          icon: Icons.nightlight_round,
          iconColor: const Color(0xFF3B82F6),
        ),
        AssessmentOption(
          id: 'fair',
          textEn: 'Fair',
          textAr: 'متوسط',
          icon: Icons.wb_sunny_outlined,
          iconColor: const Color(0xFFF59E0B),
        ),
        AssessmentOption(
          id: 'poor',
          textEn: 'Poor',
          textAr: 'سيء',
          icon: Icons.brightness_3,
          iconColor: const Color(0xFFEF4444),
        ),
      ],
    ),
    AssessmentQuestion(
      id: 'safety',
      questionEn: 'How safe do you currently feel?',
      questionAr: 'ما مدى شعورك بالأمان حالياً؟',
      options: [
        AssessmentOption(
          id: 'safe',
          textEn: 'I feel safe',
          textAr: 'أشعر بالأمان',
          icon: Icons.check_circle,
          iconColor: const Color(0xFF10B981),
        ),
        AssessmentOption(
          id: 'sometimes',
          textEn: 'Sometimes I don\'t feel safe',
          textAr: 'أحياناً لا أشعر بالأمان',
          icon: Icons.warning_amber_rounded,
          iconColor: const Color(0xFFF59E0B),
        ),
        AssessmentOption(
          id: 'often',
          textEn: 'I often don\'t feel safe',
          textAr: 'غالباً لا أشعر بالأمان',
          icon: Icons.error_outline,
          iconColor: const Color(0xFFEC4899),
        ),
        AssessmentOption(
          id: 'unsafe',
          textEn: 'I do not feel safe',
          textAr: 'لا أشعر بالأمان إطلاقاً',
          icon: Icons.cancel,
          iconColor: const Color(0xFFEF4444),
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (_result != null) return _buildResult(context, _result!, isAr);
    final question = _questions[_currentIndex];
    final selectedOption = _userAnswers[question.id];
    final isLastQuestion = _nextIndex() == -1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / _questions.length,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF139A9A),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_currentIndex + 1} of ${_questions.length}',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          if (question.stemEn != null) ...[
            Text(
              isAr ? question.stemAr! : question.stemEn!,
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.4),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            isAr ? question.questionAr : question.questionEn,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B365D),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: question.options.length,
              itemBuilder: (context, index) {
                final option = question.options[index];
                final isSelected = selectedOption == option.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _userAnswers[question.id] = option.id;
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFEDF7F7)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF139A9A)
                              : const Color(0xFFE2E8F0),
                          width: isSelected ? 1.8 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          if (option.icon != null) ...[
                            Icon(
                              option.icon,
                              color: option.iconColor ??
                                  const Color(0xFF139A9A),
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                          ] else ...[
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF139A9A)
                                      : const Color(0xFFCBD5E1),
                                  width: isSelected ? 6 : 2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Text(
                              isAr ? option.textAr : option.textEn,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? const Color(0xFF139A9A)
                                    : const Color(0xFF334155),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      backgroundColor: Colors.white,
                    ),
                    onPressed: () {
                      final prev = _prevIndex();
                      if (prev != -1) {
                        setState(() => _currentIndex = prev);
                      } else {
                        widget.onBackToStart();
                      }
                    },
                    child: Text(
                      isAr ? 'السابق' : 'Previous',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (selectedOption != null && !_saving)
                          ? const Color(0xFF139A9A)
                          : const Color(0xFFB0D8D8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: selectedOption != null && !_saving
                        ? () {
                            if (isLastQuestion) {
                              _finish();
                            } else {
                              setState(() => _currentIndex = _nextIndex());
                            }
                          }
                        : null,
                    child: Text(
                      isLastQuestion
                          ? (isAr ? 'إكمال' : 'Complete')
                          : (isAr ? 'التالي' : 'Next'),
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}