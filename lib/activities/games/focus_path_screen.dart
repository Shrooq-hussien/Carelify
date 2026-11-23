import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FocusPathScreen extends StatefulWidget {
  const FocusPathScreen({super.key});

  @override
  State<FocusPathScreen> createState() => _FocusPathScreenState();
}

class _FocusPathScreenState extends State<FocusPathScreen> {
  static const String _kCompletedActivitiesKey = 'completed_activities_v1';
  static const String _activityId = 'focus_path';

  final List<int> _levelCounts = const [10, 14, 18, 20];
  int _levelIndex = 0;
  int _nextStep = 1;
  bool _allCompleted = false;

  int get _totalNodes => _levelCounts[_levelIndex];

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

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

  void _onNodeTap(int step) {
    if (_allCompleted) return;
    if (step == _nextStep) {
      setState(() {
        if (_nextStep == _totalNodes) {
          if (_levelIndex < _levelCounts.length - 1) {
            _levelIndex++;
            _nextStep = 1;
          } else {
            _allCompleted = true;
            _saveCompletion();
          }
        } else {
          _nextStep++;
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 650),
          content: Text(
            _tr(
              'Stay calm and tap node $_nextStep next.',
              'خليكِ هادئة واضغطي على النقطة رقم $_nextStep.',
            ),
          ),
        ),
      );
    }
  }

  void _resetAll() {
    setState(() {
      _levelIndex = 0;
      _nextStep = 1;
      _allCompleted = false;
    });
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

    final double overallProgress = _allCompleted
        ? 1.0
        : ((_levelIndex + ((_nextStep - 1) / _totalNodes)) / _levelCounts.length);

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            _tr('Focus Path', 'مسار التركيز'),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _tr(
                        'Stage ${_levelIndex + 1} / ${_levelCounts.length}',
                        'المرحلة ${_levelIndex + 1} من ${_levelCounts.length}',
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: teal,
                      ),
                    ),
                    Text(
                      _tr(
                        'Node: ${(_nextStep - 1).clamp(0, _totalNodes)} / $_totalNodes',
                        'النقاط: ${(_nextStep - 1).clamp(0, _totalNodes)} / $_totalNodes',
                      ),
                      style: TextStyle(fontSize: 13.5, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: overallProgress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: card,
                  valueColor: AlwaysStoppedAnimation<Color>(teal),
                ),
                const SizedBox(height: 12),
                Text(
                  _tr(
                    'Follow the numbers from 1 to $_totalNodes with steady focus.',
                    'اتّبعي الأرقام من 1 إلى $_totalNodes بتركيز هادئ ومتزن.',
                  ),
                  style: TextStyle(fontSize: 14, color: muted),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.builder(
                    itemCount: _totalNodes,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (_, idx) {
                      final int step = idx + 1;
                      final bool isDone = _allCompleted || step < _nextStep;
                      final bool isCurrent = !_allCompleted && step == _nextStep;

                      return GestureDetector(
                        onTap: () => _onNodeTap(step),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDone
                                ? teal
                                : (isCurrent
                                    ? teal.withValues(alpha: 0.16)
                                    : card),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isCurrent
                                  ? teal
                                  : (isDone
                                      ? teal
                                      : muted.withValues(alpha: 0.25)),
                              width: isCurrent ? 2.2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isDone)
                                const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              Text(
                                '$step',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDone ? Colors.white : fg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (_allCompleted) ...[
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
                        'Wonderful focus! All 4 stages completed.',
                        'تركيز رائع! أتممتِ المراحل الأربع بالكامل.',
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
                      onPressed: _resetAll,
                      child: Text(_tr('Play Again', 'العب مرة أخرى')),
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