import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalmGardenScreen extends StatefulWidget {
  const CalmGardenScreen({super.key});

  @override
  State<CalmGardenScreen> createState() => _CalmGardenScreenState();
}

class _CalmGardenScreenState extends State<CalmGardenScreen> {
  static const String _kCompletedActivitiesKey = 'completed_activities_v1';
  static const String _activityId = 'calm_garden';

  // 0: empty, 1: seed, 2: watered sprout, 3: full bloom
  final List<int> _stages = List.filled(16, 0);

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  int get _totalProgressSteps => _stages.fold(0, (sum, s) => sum + s);
  int get _maxSteps => _stages.length * 3; // 48 steps
  int get _bloomedCount => _stages.where((s) => s == 3).length;

  Future<void> _saveCompletion() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kCompletedActivitiesKey);
    final Set<String> done = {};
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        done.addAll(decoded.map((e) => e.toString()));
      }
    }
    done.add(_activityId);
    await prefs.setString(_kCompletedActivitiesKey, jsonEncode(done.toList()));
  }

  void _advancePlot(int idx) {
    if (_stages[idx] >= 3) return;
    setState(() {
      _stages[idx]++;
    });
    if (_bloomedCount == _stages.length) {
      _saveCompletion();
    }
  }

  void _resetGarden() {
    setState(() {
      for (int i = 0; i < _stages.length; i++) {
        _stages[i] = 0;
      }
    });
  }

  String _stageLabel(int stage) {
    switch (stage) {
      case 0:
        return _tr('Plant', 'ازرعي');
      case 1:
        return _tr('Water', 'اسقي');
      case 2:
        return _tr('Bloom', 'أزهري');
      default:
        return _tr('Bloomed', 'مكتمل');
    }
  }

  IconData _stageIcon(int stage) {
    switch (stage) {
      case 0:
        return Icons.add_circle_outline_rounded;
      case 1:
        return Icons.grain_rounded;
      case 2:
        return Icons.water_drop_rounded;
      default:
        return Icons.local_florist_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF7FAFA);
    final Color card = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color fg = isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1A2538);
    final Color muted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color teal = const Color(0xFF0D8A7E);
    final bool isFull = _bloomedCount == _stages.length;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            _tr('Calm Garden', 'الحديقة الهادئة'),
            style: TextStyle(color: fg, fontWeight: FontWeight.bold),
          ),
          iconTheme: IconThemeData(color: fg),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr(
                    'Grow all 16 plots through 3 stages: plant, water, and bloom.',
                    'نمّي كل الـ 16 قطعة عبر 3 مراحل: زراعة، ثم سقي، ثم إزهار.',
                  ),
                  style: TextStyle(fontSize: 14, color: muted, height: 1.35),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _tr(
                        'Bloomed: $_bloomedCount / ${_stages.length}',
                        'المكتمل: $_bloomedCount من ${_stages.length}',
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: teal,
                      ),
                    ),
                    Text(
                      '$_totalProgressSteps / $_maxSteps',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: _totalProgressSteps / _maxSteps,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: card,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.builder(
                    itemCount: _stages.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (_, idx) {
                      final int stage = _stages[idx];
                      final bool done = stage == 3;
                      return GestureDetector(
                        onTap: () => _advancePlot(idx),
                        child: Container(
                          decoration: BoxDecoration(
                            color: done
                                ? const Color(0xFF10B981).withValues(alpha: 0.16)
                                : card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: done
                                  ? const Color(0xFF10B981)
                                  : muted.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _stageIcon(stage),
                                size: 26,
                                color: done ? const Color(0xFF10B981) : teal,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _stageLabel(stage),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: done ? const Color(0xFF10B981) : fg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (isFull) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _tr(
                        'Your garden is in full peaceful bloom!',
                        'حديقتكِ الآن مزهرة ومكتملة بالكامل!',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: teal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: _resetGarden,
                      child: Text(_tr('Grow Again', 'ازرعي مرة أخرى')),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}