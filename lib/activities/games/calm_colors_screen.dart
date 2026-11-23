import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalmColorsScreen extends StatefulWidget {
  const CalmColorsScreen({super.key});

  @override
  State<CalmColorsScreen> createState() => _CalmColorsScreenState();
}

class _CalmColorsScreenState extends State<CalmColorsScreen> {
  static const String _kCompletedActivitiesKey = 'completed_activities_v1';
  static const String _activityId = 'calm_colors';

  final List<dynamic> _palette = const [
    {'nameEn': 'Mint', 'nameAr': 'نعناعي', 'color': Color(0xFF99F6E4)},
    {'nameEn': 'Sky Blue', 'nameAr': 'سماوي', 'color': Color(0xFFBAE6FD)},
    {'nameEn': 'Lavender', 'nameAr': 'لافندر', 'color': Color(0xFFDDD6FE)},
    {'nameEn': 'Warm Cream', 'nameAr': 'كريمي دافئ', 'color': Color(0xFFFDE68A)},
    {'nameEn': 'Soft Sage', 'nameAr': 'مريمي هادئ', 'color': Color(0xFFBBF7D0)},
    {'nameEn': 'Blush', 'nameAr': 'وردي ناعم', 'color': Color(0xFFFECDD3)},
    {'nameEn': 'Ocean Mist', 'nameAr': 'ضباب البحر', 'color': Color(0xFFA5F3FC)},
    {'nameEn': 'Soft Lilac', 'nameAr': 'ليلكي', 'color': Color(0xFFE9D5FF)},
    {'nameEn': 'Sand', 'nameAr': 'رملي', 'color': Color(0xFFFDE68A)},
    {'nameEn': 'Meadow', 'nameAr': 'مروج', 'color': Color(0xFFC7F9CC)},
    {'nameEn': 'Ice Blue', 'nameAr': 'أزرق جليدي', 'color': Color(0xFFDBEAFE)},
    {'nameEn': 'Peach', 'nameAr': 'خوخي هادئ', 'color': Color(0xFFFED7AA)},
    {'nameEn': 'Aqua', 'nameAr': 'أكوا ناعم', 'color': Color(0xFFCCFBF1)},
    {'nameEn': 'Periwinkle', 'nameAr': 'بنفسجي مائي', 'color': Color(0xFFE0E7FF)},
    {'nameEn': 'Honey', 'nameAr': 'عسلي خفيف', 'color': Color(0xFFFEF3C7)},
    {'nameEn': 'Rose Quartz', 'nameAr': 'كوارتز وردي', 'color': Color(0xFFFCE7F3)},
  ];

  final int _totalRounds = 3;
  final int _pickPerRound = 5;
  int _round = 1;
  final Set<int> _selectedIndices = {};
  bool _allCompleted = false;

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

  void _toggleColor(int index) {
    if (_allCompleted) return;
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices.remove(index);
      } else if (_selectedIndices.length < _pickPerRound) {
        _selectedIndices.add(index);
      }
    });
  }

  void _nextRound() {
    if (_selectedIndices.length < _pickPerRound) return;
    setState(() {
      if (_round < _totalRounds) {
        _round++;
        _selectedIndices.clear();
      } else {
        _allCompleted = true;
        _saveCompletion();
      }
    });
  }

  void _resetAll() {
    setState(() {
      _round = 1;
      _selectedIndices.clear();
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

    final Color previewColor = _selectedIndices.isNotEmpty
        ? (_palette[_selectedIndices.last]['color'] as Color)
        : card;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            _tr('Calm Colors', 'الألوان الهادئة'),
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
                        'Palette $_round / $_totalRounds',
                        'اللوحة $_round من $_totalRounds',
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: teal,
                      ),
                    ),
                    Text(
                      _tr(
                        'Picked: ${_selectedIndices.length} / $_pickPerRound',
                        'المختار: ${_selectedIndices.length} / $_pickPerRound',
                      ),
                      style: TextStyle(fontSize: 13.5, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  height: 76,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: previewColor.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: teal.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _selectedIndices.map((idx) {
                      final Color c = _palette[idx]['color'] as Color;
                      return Container(
                        width: 34,
                        height: 34,
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(color: fg.withValues(alpha: 0.35)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.builder(
                    itemCount: _palette.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemBuilder: (_, idx) {
                      final Map<String, dynamic> sw = _palette[idx];
                      final Color col = sw['color'] as Color;
                      final String label = isAr ? sw['nameAr'] : sw['nameEn'];
                      final bool picked = _selectedIndices.contains(idx);

                      return GestureDetector(
                        onTap: () => _toggleColor(idx),
                        child: Container(
                          decoration: BoxDecoration(
                            color: col,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: picked ? fg : Colors.transparent,
                              width: picked ? 2.5 : 0,
                            ),
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1A2538),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                if (_allCompleted) ...[
                  Text(
                    _tr(
                      'All $_totalRounds calm palettes crafted!',
                      'تم تنسيق كل اللوحات الهادئة الـ $_totalRounds!',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(height: 10),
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
                      child: Text(_tr('Start Again', 'ابدئي من جديد')),
                    ),
                  ),
                ] else
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedIndices.length == _pickPerRound
                            ? teal
                            : muted.withValues(alpha: 0.35),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: _selectedIndices.length == _pickPerRound
                          ? _nextRound
                          : null,
                      child: Text(
                        _round < _totalRounds
                            ? _tr('Next Palette', 'اللوحة التالية')
                            : _tr('Finish', 'إنهاء'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}