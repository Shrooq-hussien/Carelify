import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryStepsScreen extends StatefulWidget {
  const MemoryStepsScreen({super.key});

  @override
  State<MemoryStepsScreen> createState() => _MemoryStepsScreenState();
}

class _MemoryStepsScreenState extends State<MemoryStepsScreen> {
  static const String _kCompletedActivitiesKey = 'completed_activities_v1';
  static const String _activityId = 'memory_steps';

  final List<IconData> _symbols = const [
    Icons.local_florist_rounded,
    Icons.wb_sunny_rounded,
    Icons.water_drop_rounded,
    Icons.nights_stay_rounded,
    Icons.eco_rounded,
    Icons.cloud_rounded,
    Icons.star_rounded,
    Icons.spa_rounded,
  ];

  final List<Color> _symbolColors = const [
    Color(0xFF0D9488),
    Color(0xFFD97706),
    Color(0xFF0284C7),
    Color(0xFF7C3AED),
    Color(0xFF16A34A),
    Color(0xFF4F46E5),
    Color(0xFFE11D48),
    Color(0xFF0D8A7E),
  ];

  final int _totalLevels = 6;
  int _level = 1;
  List<int> _sequence = [];
  int _inputIndex = 0;
  bool _showingSequence = true;
  int? _highlightedStepPos;
  bool _allCompleted = false;
  Timer? _previewTimer;

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  @override
  void initState() {
    super.initState();
    _startLevel(1);
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    super.dispose();
  }

  void _startLevel(int lvl) {
    _previewTimer?.cancel();
    final int seqLen = 4 + lvl; // Level 1 => 5, Level 6 => 10
    final rng = Random();
    final seq = List<int>.generate(seqLen, (_) => rng.nextInt(_symbols.length));

    setState(() {
      _level = lvl;
      _sequence = seq;
      _inputIndex = 0;
      _showingSequence = true;
      _highlightedStepPos = 0;
      _allCompleted = false;
    });

    int currentPos = 0;
    _previewTimer = Timer.periodic(const Duration(milliseconds: 650), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (currentPos < _sequence.length - 1) {
        currentPos++;
        setState(() => _highlightedStepPos = currentPos);
      } else {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 450), () {
          if (!mounted) return;
          setState(() {
            _showingSequence = false;
            _highlightedStepPos = null;
          });
        });
      }
    });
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

  void _onTileTap(int symbolIdx) {
    if (_showingSequence || _allCompleted) return;
    if (_sequence[_inputIndex] == symbolIdx) {
      setState(() {
        if (_inputIndex == _sequence.length - 1) {
          if (_level < _totalLevels) {
            final next = _level + 1;
            Future.delayed(const Duration(milliseconds: 400), () {
              if (mounted) _startLevel(next);
            });
          } else {
            _allCompleted = true;
            _saveCompletion();
          }
        } else {
          _inputIndex++;
        }
      });
    } else {
      setState(() => _inputIndex = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 750),
          content: Text(
            _tr(
              'Take a calm breath and repeat the sequence from step 1.',
              'خذي نفساً هادئاً وابدئي التسلسل من الخطوة الأولى.',
            ),
          ),
        ),
      );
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

    final int? activeSymbolFromPreview =
        (_showingSequence && _highlightedStepPos != null)
            ? _sequence[_highlightedStepPos!]
            : null;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            _tr('Memory Steps', 'خطوات الذاكرة'),
            style: TextStyle(color: fg, fontWeight: FontWeight.bold),
          ),
          iconTheme: IconThemeData(color: fg),
          actions: [
            TextButton(
              onPressed: () => _startLevel(_level),
              child: Text(
                _tr('Replay', 'إعادة العرض'),
                style: TextStyle(color: teal, fontWeight: FontWeight.w600),
              ),
            ),
          ],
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
                        'Level $_level / $_totalLevels',
                        'المستوى $_level من $_totalLevels',
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: teal,
                      ),
                    ),
                    Text(
                      _tr(
                        'Steps: ${_sequence.length}',
                        'عدد الخطوات: ${_sequence.length}',
                      ),
                      style: TextStyle(fontSize: 13.5, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _allCompleted ? 1.0 : (_level - 1) / _totalLevels,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: card,
                  valueColor: AlwaysStoppedAnimation<Color>(teal),
                ),
                const SizedBox(height: 14),
                Text(
                  _showingSequence
                      ? _tr(
                          'Watch the highlighted symbols carefully...',
                          'راقبي الرموز المضاءة بتركيز وهدوء...',
                        )
                      : _tr(
                          'Now tap the symbols in the exact order ($_inputIndex/${_sequence.length}).',
                          'الآن اضغطي على الرموز بنفس الترتيب ($_inputIndex/${_sequence.length}).',
                        ),
                  style: TextStyle(fontSize: 14, color: muted, height: 1.4),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_sequence.length, (i) {
                      final bool doneStep = !_showingSequence && i < _inputIndex;
                      final bool previewStep =
                          _showingSequence && _highlightedStepPos == i;
                      return Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: (doneStep || previewStep)
                              ? teal
                              : teal.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: (doneStep || previewStep)
                                  ? Colors.white
                                  : fg,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: GridView.builder(
                    itemCount: _symbols.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (_, idx) {
                      final bool isLit = activeSymbolFromPreview == idx;
                      final Color symColor = _symbolColors[idx];

                      return GestureDetector(
                        onTap: () => _onTileTap(idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          decoration: BoxDecoration(
                            color: isLit
                                ? symColor.withValues(alpha: 0.25)
                                : card,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isLit
                                  ? symColor
                                  : symColor.withValues(alpha: 0.25),
                              width: isLit ? 2.5 : 1.2,
                            ),
                          ),
                          child: Icon(
                            _symbols[idx],
                            size: 32,
                            color: symColor,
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
                        'Amazing! You completed all $_totalLevels memory levels!',
                        'رائع! أتممتِ كل مستويات الذاكرة الـ $_totalLevels!',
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
                      onPressed: () => _startLevel(1),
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