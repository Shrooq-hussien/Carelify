import 'package:flutter/material.dart';

import '../assessment/assessment_repository.dart';
import '../core/analytics/trend.dart';
import '../core/checkin/checkin_repository.dart';
import '../core/clinical/instruments.dart';
import '../core/clinical/severity_labels.dart';
import '../safety/safety_service.dart';
import 'trend_chart.dart';

/// Progress dashboard (SRS FR-PRG-001..003, Handbook Ch. 8.3).
///
/// Rules this screen follows:
///  * Shows the TREND over time, not just one number.
///  * The safety signal is shown in its OWN card and is never averaged into
///    or hidden behind a score (FR-PRG-002).
///  * Describes ranges and changes only. It never says someone "has" a
///    condition and never interprets a change clinically.
///  * Everything comes from the data saved on the device (encrypted).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _assessments = []; // newest first
  List<Map<String, dynamic>> _checkIns = []; // newest first
  int _streak = 0;

  static const List<String> _moodEn = ['Great', 'Good', 'Okay', 'Low', 'Heavy'];
  static const List<String> _moodAr = ['رائع', 'جيد', 'عادي', 'منخفض', 'متعب'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final a = await AssessmentRepository.history();
    final c = await CheckInRepository.all();
    final s = await CheckInRepository.streak();
    if (!mounted) return;
    setState(() {
      _assessments = a;
      _checkIns = c;
      _streak = s;
      _loading = false;
    });
  }

  // ---------- small helpers ----------

  int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;
  String _date(dynamic iso) => '$iso'.split('T').first;

  Widget _card({required Widget child, Color? color, Color? borderColor}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? (dark ? const Color(0xFF1E293B) : Colors.white),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: borderColor ??
                (dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
      ),
      child: child,
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF139A9A))),
      );

  String _changeText(int? change, bool isAr) {
    if (change == null) return '';
    if (change == 0) return isAr ? 'بدون تغيير منذ آخر مرة' : 'No change since last time';
    final n = change.abs();
    if (change < 0) {
      return isAr ? 'انخفض $n منذ آخر مرة' : 'Down $n since last time';
    }
    return isAr ? 'ارتفع $n منذ آخر مرة' : 'Up $n since last time';
  }

  // ---------- sections ----------

  Widget _summaryChips(bool isAr) {
    final last14 = lastNOldestFirst(_checkIns, 14).length;
    Widget chip(IconData icon, String text) => Expanded(
          child: _card(
            child: Column(
              children: [
                Icon(icon, color: const Color(0xFF139A9A)),
                const SizedBox(height: 6),
                Text(text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        chip(Icons.local_fire_department_outlined,
            isAr ? '$_streak يوم متتالي' : '$_streak-day streak'),
        const SizedBox(width: 12),
        chip(Icons.check_circle_outline,
            isAr ? '$last14 تسجيل حالة' : '$last14 check-ins'),
      ],
    );
  }

  Widget _scoreSection({
    required bool isAr,
    required String title,
    required String key, // 'phq9' or 'gad7'
    required int max,
    required List<double> guides,
    required Color color,
  }) {
    final totals = [for (final r in _assessments) _int(r['${key}Total'])];
    final latest = _assessments.first;
    final band = bandFromName(latest['${key}Band'] as String?);
    final change = changeSinceLast(totals);
    final chart = lastNOldestFirst(totals, 12).map((e) => e.toDouble()).toList();

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(title),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${totals.first}',
                  style: const TextStyle(
                      fontSize: 34, fontWeight: FontWeight.bold)),
              Text(' / $max',
                  style: const TextStyle(
                      fontSize: 15, color: Color(0xFF64748B))),
              const Spacer(),
              if (band != null)
                Text(bandLabel(band, isAr),
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${_date(latest['dateIso'])}${change == null ? '' : '  ·  ${_changeText(change, isAr)}'}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),
          if (totals.length >= 2)
            TrendChart(
              values: chart,
              maxY: max.toDouble(),
              guides: guides,
              color: color,
            )
          else
            Text(
              isAr
                  ? 'أعد الفحص لاحقاً لترى كيف تتغير النتيجة مع الوقت.'
                  : 'Repeat the screening later to see how this changes over time.',
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
        ],
      ),
    );
  }

  Widget _moodSection(bool isAr) {
    final recent = lastNOldestFirst(_checkIns, 14);
    final levels = [for (final c in recent) moodLevel(_int(c['mood'])).toDouble()];
    final sleep = average([for (final c in recent) _int(c['sleepHours'])]);
    final int rawMood = _int(_checkIns.first['mood']);
    final int lastMood = rawMood < 0 ? 0 : (rawMood > 4 ? 4 : rawMood);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(isAr ? 'مزاجك في آخر تسجيلات' : 'Your mood, recent check-ins'),
          Row(
            children: [
              Text(
                isAr ? 'آخر تسجيل: ${_moodAr[lastMood]}' : 'Last: ${_moodEn[lastMood]}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (sleep != null)
                Text(
                  isAr
                      ? 'متوسط النوم: ${sleep.toStringAsFixed(1)} ساعة'
                      : 'Avg sleep: ${sleep.toStringAsFixed(1)} h',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (levels.length >= 2)
            TrendChart(
              values: levels,
              maxY: 4,
              guides: const [],
              showLabels: false,
              color: const Color(0xFF3B82F6),
              height: 110,
            )
          else
            Text(
              isAr
                  ? 'سجّل حالتك لعدة أيام لترى الاتجاه.'
                  : 'Check in over a few days to see a trend.',
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          if (levels.length >= 2)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                isAr ? 'الأعلى = مزاج أفضل' : 'Higher = better mood',
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
              ),
            ),
        ],
      ),
    );
  }

  /// Separate from every score on purpose (FR-PRG-002). Wording avoids false
  /// reassurance: "nothing flagged" is not the same as "safe".
  Widget _safetySection(bool isAr) {
    final latest = _assessments.first;
    final flagged = latest['safetyFlag'] == true;
    return _card(
      color: flagged ? const Color(0xFFFEF2F2) : null,
      borderColor: flagged ? const Color(0xFFFECACA) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(isAr ? 'الأمان والدعم' : 'Safety and support'),
          Text(
            flagged
                ? (isAr
                    ? 'في فحصك بتاريخ ${_date(latest['dateIso'])} ذكرت مشاعر أو أفكاراً تتعلق بالأمان. الدعم متاح لك دائماً.'
                    : 'In your screening on ${_date(latest['dateIso'])} you mentioned feelings or thoughts about safety. Support is always available to you.')
                : (isAr
                    ? 'لم يُسجَّل شيء في فحصك الأخير. إذا تغيّر ذلك في أي وقت، الدعم على بُعد ضغطة واحدة.'
                    : 'Nothing was flagged in your latest screening. If that changes at any time, support is one tap away.'),
            style: const TextStyle(fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => SafetyService.open(trigger: 'dashboard'),
            icon: const Icon(Icons.favorite_border, color: Color(0xFF139A9A)),
            label: Text(isAr ? 'عرض خيارات الدعم' : 'See support options',
                style: const TextStyle(
                    color: Color(0xFF139A9A), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _empty(bool isAr) {
    return _card(
      child: Column(
        children: [
          const Icon(Icons.insights_outlined, size: 44, color: Color(0xFF139A9A)),
          const SizedBox(height: 10),
          Text(
            isAr ? 'لا توجد بيانات بعد' : 'No data yet',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            isAr
                ? 'أكمل الفحص الأولي وسجّل حالتك اليومية، وسترى هنا تغيّر حالتك مع الوقت.'
                : 'Complete the first screening and do daily check-ins, and you will see how things change over time here.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), height: 1.45),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final bool hasAny = _assessments.isNotEmpty || _checkIns.isNotEmpty;

    return Scaffold(
      backgroundColor: dark ? Theme.of(context).scaffoldBackgroundColor : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(isAr ? 'لوحة المتابعة' : 'Well-being Dashboard',
            style: TextStyle(
                color: dark ? Colors.white : const Color(0xFF1B365D),
                fontWeight: FontWeight.bold)),
        backgroundColor: dark ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: dark ? Colors.white : const Color(0xFF1B365D)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                children: [
                  if (!hasAny) _empty(isAr),
                  if (hasAny) _summaryChips(isAr),
                  if (_assessments.isNotEmpty) ...[
                    _scoreSection(
                      isAr: isAr,
                      title: isAr
                          ? 'أعراض المزاج المنخفض (PHQ-9)'
                          : 'Low mood symptoms (PHQ-9)',
                      key: 'phq9',
                      max: Phq9.maxScore,
                      guides: const [5, 10, 15, 20],
                      color: const Color(0xFF139A9A),
                    ),
                    _scoreSection(
                      isAr: isAr,
                      title: isAr
                          ? 'أعراض القلق (GAD-7)'
                          : 'Anxiety symptoms (GAD-7)',
                      key: 'gad7',
                      max: Gad7.maxScore,
                      guides: const [5, 10, 15],
                      color: const Color(0xFF6366F1),
                    ),
                  ],
                  if (_checkIns.isNotEmpty) _moodSection(isAr),
                  if (_assessments.isNotEmpty) _safetySection(isAr),
                  if (hasAny)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        isAr
                            ? 'هذه ملخصات فحص أولي لمتابعة حالتك وليست تشخيصاً. تحدث مع مختص إذا كنت قلقاً بشأن نتائجك.'
                            : 'These are screening summaries to help you track how you feel, not a diagnosis. Talk to a professional if you are worried about your results.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF94A3B8), height: 1.4),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
