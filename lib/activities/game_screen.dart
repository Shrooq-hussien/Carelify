import 'package:flutter/material.dart';

import 'games/calm_colors_screen.dart';
import 'games/calm_garden_screen.dart';
import 'games/focus_path_screen.dart';
import 'games/gentle_bubbles_screen.dart';
import 'games/memory_steps_screen.dart';
import 'games/mindful_maze_screen.dart';

class GameScreen extends StatelessWidget {
  final Map<String, dynamic>? gameData;

  const GameScreen({super.key, this.gameData});

  static const List<dynamic> availableGames = [
    {
      'id': 'focus_path',
      'durationEn': '3 min',
      'durationAr': '3 د',
      'titleEn': 'Focus Path',
      'titleAr': 'مسار التركيز',
      'descEn': 'A calming game to improve focus',
      'descAr': 'لعبة هادئة لتحسين التركيز',
      'icon': Icons.route_rounded,
    },
    {
      'id': 'memory_steps',
      'durationEn': '5 min',
      'durationAr': '5 د',
      'titleEn': 'Memory Steps',
      'titleAr': 'خطوات الذاكرة',
      'descEn': 'Boost your memory, gently',
      'descAr': 'عززي ذاكرتكِ بهدوء',
      'icon': Icons.grid_view_rounded,
    },
    {
      'id': 'calm_garden',
      'durationEn': '4 min',
      'durationAr': '4 د',
      'titleEn': 'Calm Garden',
      'titleAr': 'الحديقة الهادئة',
      'descEn': 'Grow a peaceful garden',
      'descAr': 'ازرعي حديقة مليئة بالسكينة',
      'icon': Icons.eco_rounded,
    },
    {
      'id': 'calm_colors',
      'durationEn': '4 min',
      'durationAr': '4 د',
      'titleEn': 'Calm Colors',
      'titleAr': 'الألوان الهادئة',
      'descEn': 'Relax and unwind with color',
      'descAr': 'استرخي وهدّئي بالكِ بالألوان',
      'icon': Icons.palette_rounded,
    },
    {
      'id': 'mindful_maze',
      'durationEn': '4 min',
      'durationAr': '4 د',
      'titleEn': 'Mindful Maze',
      'titleAr': 'متاهة السكينة',
      'descEn': 'Find a calm path without rush',
      'descAr': 'طريق هادئ للتركيز بدون استعجال',
      'icon': Icons.alt_route_rounded,
    },
    {
      'id': 'gentle_bubbles',
      'durationEn': '3 min',
      'durationAr': '3 د',
      'titleEn': 'Gentle Bubbles',
      'titleAr': 'فقاعات الهدوء',
      'descEn': 'Pop soft bubbles to unwind',
      'descAr': 'فرّغي التوتر بفقاعات هادئة',
      'icon': Icons.bubble_chart_rounded,
    },
  ];

  Widget _buildGamePage(String id) {
    switch (id) {
      case 'focus_path':
        return const FocusPathScreen();
      case 'memory_steps':
        return const MemoryStepsScreen();
      case 'calm_garden':
        return const CalmGardenScreen();
      case 'calm_colors':
        return const CalmColorsScreen();
      case 'mindful_maze':
        return const MindfulMazeScreen();
      case 'gentle_bubbles':
        return const GentleBubblesScreen();
      default:
        return const FocusPathScreen();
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

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            isAr ? 'الألعاب المتاحة' : 'Available Games',
            style: TextStyle(color: fg, fontWeight: FontWeight.bold),
          ),
          iconTheme: IconThemeData(color: fg),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: availableGames.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.92,
                ),
                itemBuilder: (context, index) {
                  final game = availableGames[index];
                  final String id = game['id'] as String;
                  final String title = isAr ? game['titleAr'] : game['titleEn'];
                  final String desc = isAr ? game['descAr'] : game['descEn'];
                  final String duration =
                      isAr ? game['durationAr'] : game['durationEn'];

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: muted.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: teal.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                game['icon'] as IconData,
                                color: teal,
                                size: 22,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 13,
                                  color: muted,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  duration,
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Expanded(
                          child: Text(
                            desc,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: muted,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 34,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: teal,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => _buildGamePage(id),
                                ),
                              );
                            },
                            child: Text(
                              isAr ? 'ابدئي' : 'Play',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}