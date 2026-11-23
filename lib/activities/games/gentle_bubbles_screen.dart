import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GentleBubblesScreen extends StatefulWidget {
  const GentleBubblesScreen({super.key});

  @override
  State<GentleBubblesScreen> createState() => _GentleBubblesScreenState();
}

class _GentleBubblesScreenState extends State<GentleBubblesScreen> {
  static const String _kCompletedActivitiesKey = 'completed_activities_v1';
  static const String _activityId = 'gentle_bubbles';

  final int _waves = 3;
  final int _bubblesPerWave = 10;
  int _wave = 1;
  List<bool> _popped = List.filled(10, false);
  int _totalPopped = 0;
  bool _allCompleted = false;

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  int get _wavePoppedCount => _popped.where((p) => p).length;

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

  void _popBubble(int index) {
    if (_popped[index] || _allCompleted) return;
    setState(() {
      _popped[index] = true;
      _totalPopped++;
      if (_wavePoppedCount == _bubblesPerWave) {
        if (_wave < _waves) {
          _wave++;
          _popped = List.filled(_bubblesPerWave, false);
        } else {
          _allCompleted = true;
          _saveCompletion();
        }
      }
    });
  }

  void _resetAll() {
    setState(() {
      _wave = 1;
      _popped = List.filled(_bubblesPerWave, false);
      _totalPopped = 0;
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
    final int grandTotal = _waves * _bubblesPerWave; // 30

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            _tr('Gentle Bubbles', 'فقاعات الهدوء'),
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
                        'Wave $_wave / $_waves',
                        'الموجة $_wave من $_waves',
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: teal,
                      ),
                    ),
                    Text(
                      _tr(
                        'Cleared: $_totalPopped / $grandTotal',
                        'المفرّغ: $_totalPopped من $grandTotal',
                      ),
                      style: TextStyle(fontSize: 13.5, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _totalPopped / grandTotal,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: card,
                  valueColor: AlwaysStoppedAnimation<Color>(teal),
                ),
                const SizedBox(height: 12),
                Text(
                  _tr(
                    'Tap each bubble gently across 3 calming waves (30 bubbles).',
                    'اضغطي على كل فقاعة برفق عبر 3 موجات هادئة (30 فقاعة).',
                  ),
                  style: TextStyle(fontSize: 14, color: muted),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: GridView.builder(
                    itemCount: _bubblesPerWave,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemBuilder: (_, idx) {
                      final bool isPopped = _popped[idx];
                      return GestureDetector(
                        onTap: () => _popBubble(idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          decoration: BoxDecoration(
                            color: isPopped
                                ? card.withValues(alpha: 0.45)
                                : teal.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: isPopped
                                  ? muted.withValues(alpha: 0.2)
                                  : teal.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              isPopped
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.bubble_chart_rounded,
                              size: 40,
                              color: isPopped ? muted : teal,
                            ),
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
                        'All 30 gentle bubbles cleared!',
                        'تم تفريغ كل الـ 30 فقاعة بهدوء!',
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