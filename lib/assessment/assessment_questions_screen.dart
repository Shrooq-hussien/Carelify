import 'package:flutter/material.dart';

class AssessmentQuestion {
  final String id;
  final String questionEn;
  final String questionAr;
  final List<AssessmentOption> options;

  AssessmentQuestion({
    required this.id,
    required this.questionEn,
    required this.questionAr,
    required this.options,
  });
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

  final List<AssessmentQuestion> _questions = [
    AssessmentQuestion(
      id: 'anxiety',
      questionEn:
          'In the past 2 weeks, how often have you felt nervous, anxious, or on edge?',
      questionAr:
          'في الأسبوعين الماضيين، كم مرة شعرت بالعصبية أو القلق أو التوتر؟',
      options: [
        AssessmentOption(id: '0', textEn: 'Not at all', textAr: 'على الإطلاق'),
        AssessmentOption(
            id: '1', textEn: 'Several days', textAr: 'عدة أيام'),
        AssessmentOption(
            id: '2',
            textEn: 'More than half the days',
            textAr: 'أكثر من نصف الأيام'),
        AssessmentOption(
            id: '3', textEn: 'Nearly every day', textAr: 'تقريباً كل يوم'),
      ],
    ),
    AssessmentQuestion(
      id: 'interest',
      questionEn:
          'In the past 2 weeks, how often have you had little interest or pleasure in doing things?',
      questionAr:
          'في الأسبوعين الماضيين، كم مرة قل اهتمامك أو استمتاعك بالأنشطة؟',
      options: [
        AssessmentOption(id: '0', textEn: 'Not at all', textAr: 'على الإطلاق'),
        AssessmentOption(
            id: '1', textEn: 'Several days', textAr: 'عدة أيام'),
        AssessmentOption(
            id: '2',
            textEn: 'More than half the days',
            textAr: 'أكثر من نصف الأيام'),
        AssessmentOption(
            id: '3', textEn: 'Nearly every day', textAr: 'تقريباً كل يوم'),
      ],
    ),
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
    final question = _questions[_currentIndex];
    final selectedOption = _userAnswers[question.id];
    final isLastQuestion = _currentIndex == _questions.length - 1;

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
                      if (_currentIndex > 0) {
                        setState(() => _currentIndex--);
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
                      backgroundColor: selectedOption != null
                          ? const Color(0xFF139A9A)
                          : const Color(0xFFB0D8D8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: selectedOption != null
                        ? () {
                            if (isLastQuestion) {
                              widget.onComplete();
                            } else {
                              setState(() => _currentIndex++);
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