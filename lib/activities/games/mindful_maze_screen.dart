import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MindfulMazeScreen extends StatefulWidget {
  const MindfulMazeScreen({super.key});

  @override
  State<MindfulMazeScreen> createState() => _MindfulMazeScreenState();
}

class _MindfulMazeScreenState extends State<MindfulMazeScreen> {
  static const String _kCompletedActivitiesKey = 'completed_activities_v1';
  static const String _activityId = 'mindful_maze';

  // 0: start, 1: path, 2: wall, 3: goal (9x9 levels)
  final List<List<List<int>>> _levels = const [
    [
      [0, 1, 2, 1, 1, 1, 2, 1, 1],
      [2, 1, 2, 1, 2, 1, 2, 1, 2],
      [1, 1, 1, 1, 2, 1, 1, 1, 1],
      [1, 2, 2, 1, 2, 2, 2, 2, 1],
      [1, 1, 2, 1, 1, 1, 1, 2, 1],
      [2, 1, 2, 2, 2, 2, 1, 2, 1],
      [1, 1, 1, 1, 1, 2, 1, 1, 1],
      [1, 2, 2, 2, 1, 2, 2, 2, 1],
      [1, 1, 1, 1, 1, 1, 1, 2, 3],
    ],
    [
      [0, 1, 1, 2, 1, 1, 1, 2, 1],
      [2, 2, 1, 2, 1, 2, 1, 2, 1],
      [1, 1, 1, 1, 1, 2, 1, 1, 1],
      [1, 2, 2, 2, 1, 2, 2, 2, 2],
      [1, 1, 1, 2, 1, 1, 1, 1, 1],
      [2, 2, 1, 2, 2, 2, 2, 2, 1],
      [1, 1, 1, 1, 1, 1, 2, 1, 1],
      [1, 2, 2, 2, 2, 1, 2, 1, 2],
      [1, 1, 1, 1, 1, 1, 1, 1, 3],
    ],
  ];

  int _levelIdx = 0;
  int _row = 0;
  int _col = 0;
  bool _allCompleted = false;

  List<List<int>> get _grid => _levels[_levelIdx];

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

  void _move(int dRow, int dCol) {
    if (_allCompleted) return;
    final int nextR = _row + dRow;
    final int nextC = _col + dCol;
    if (nextR < 0 ||
        nextR >= _grid.length ||
        nextC < 0 ||
        nextC >= _grid[0].length) {
      return;
    }
    final int cell = _grid[nextR][nextC];
    if (cell == 2) return;

    setState(() {
      _row = nextR;
      _col = nextC;
      if (cell == 3) {
        if (_levelIdx < _levels.length - 1) {
          _levelIdx++;
          _row = 0;
          _col = 0;
        } else {
          _allCompleted = true;
          _saveCompletion();
        }
      }
    });
  }

  void _resetAll() {
    setState(() {
      _levelIdx = 0;
      _row = 0;
      _col = 0;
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

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            _tr('Mindful Maze', 'متاهة السكينة'),
            style: TextStyle(color: fg, fontWeight: FontWeight.bold),
          ),
          iconTheme: IconThemeData(color: fg),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _tr(
                        'Maze ${_levelIdx + 1} / ${_levels.length}',
                        'المتاهة ${_levelIdx + 1} من ${_levels.length}',
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: teal,
                      ),
                    ),
                    Text(
                      _tr('9x9 Calm Grid', 'شبكة 9×9'),
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: List.generate(_grid.length, (r) {
                        return Expanded(
                          child: Row(
                            children: List.generate(_grid[r].length, (c) {
                              final int cell = _grid[r][c];
                              final bool isPlayer = (_row == r && _col == c);
                              final bool isGoal = (cell == 3);
                              final bool isWall = (cell == 2);

                              Color cellColor = teal.withValues(alpha: 0.08);
                              if (isWall) {
                                cellColor = muted.withValues(alpha: 0.25);
                              } else if (isGoal) {
                                cellColor = const Color(0xFF10B981)
                                    .withValues(alpha: 0.22);
                              }

                              return Expanded(
                                child: Container(
                                  margin: const EdgeInsets.all(1.5),
                                  decoration: BoxDecoration(
                                    color: cellColor,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Center(
                                    child: isPlayer
                                        ? CircleAvatar(
                                            radius: 10,
                                            backgroundColor: teal,
                                            child: const Icon(
                                              Icons.spa_rounded,
                                              size: 12,
                                              color: Colors.white,
                                            ),
                                          )
                                        : (isGoal
                                            ? const Icon(
                                                Icons.flag_rounded,
                                                size: 16,
                                                color: Color(0xFF10B981),
                                              )
                                            : null),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (_allCompleted) ...[
                  Text(
                    _tr(
                      'Both calm mazes completed peacefully!',
                      'تم إتمام المتاهتين بهدوء وسكينة!',
                    ),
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
                      child: Text(_tr('Play Again', 'العب مرة أخرى')),
                    ),
                  ),
                ] else
                  Column(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => _move(-1, 0),
                        icon: const Icon(Icons.keyboard_arrow_up_rounded),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton.filledTonal(
                            onPressed: () => _move(0, isAr ? 1 : -1),
                            icon: const Icon(Icons.keyboard_arrow_left_rounded),
                          ),
                          const SizedBox(width: 28),
                          IconButton.filledTonal(
                            onPressed: () => _move(0, isAr ? -1 : 1),
                            icon: const Icon(Icons.keyboard_arrow_right_rounded),
                          ),
                        ],
                      ),
                      IconButton.filledTonal(
                        onPressed: () => _move(1, 0),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}