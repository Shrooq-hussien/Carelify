import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ai/ai_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../home/home_screen.dart';
import '../journal/journal_screen.dart';
import '../profile/profile_screen.dart';
import 'breathing_screen.dart';
import 'exercises_screen.dart';
import 'game_screen.dart';

enum ActivityTab { games, breathing, exercises }

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  static const List<String> _kQuizPossibleKeys = [
    'assessment_quiz_completed_v1',
    'quiz_completed',
    'is_quiz_completed',
    'assessment_completed',
    'completed_assessment',
    'has_completed_quiz',
  ];

  ActivityTab _selectedTab = ActivityTab.games;
  bool _exercisesUnlocked = false;
  bool _loadingState = true;

  final List<dynamic> _gamesList = [
    {
      'id': 'focus_path',
      'durationEn': '3 min',
      'durationAr': '3 د',
      'titleEn': 'Focus Path',
      'titleAr': 'مسار التركيز',
      'descEn': 'A calming game to improve focus',
      'descAr': 'لعبة هادئة لتحسين التركيز',
      'image': 'assets/images/game_focus_path.png',
      'icon': Icons.route_rounded,
      'badgeColor': const Color(0xFF7DD3FC),
    },
    {
      'id': 'memory_steps',
      'durationEn': '5 min',
      'durationAr': '5 د',
      'titleEn': 'Memory Steps',
      'titleAr': 'خطوات الذاكرة',
      'descEn': 'Boost your memory, gently',
      'descAr': 'عززي ذاكرتكِ بهدوء',
      'image': 'assets/images/game_memory_steps.png',
      'icon': Icons.grid_view_rounded,
      'badgeColor': const Color(0xFF93C5FD),
    },
    {
      'id': 'calm_garden',
      'durationEn': '4 min',
      'durationAr': '4 د',
      'titleEn': 'Calm Garden',
      'titleAr': 'الحديقة الهادئة',
      'descEn': 'Grow a peaceful garden',
      'descAr': 'ازرعي حديقة مليئة بالسكينة',
      'image': 'assets/images/game_calm_garden.png',
      'icon': Icons.eco_rounded,
      'badgeColor': const Color(0xFF86EFAC),
    },
    {
      'id': 'calm_colors',
      'durationEn': '4 min',
      'durationAr': '4 د',
      'titleEn': 'Calm Colors',
      'titleAr': 'الألوان الهادئة',
      'descEn': 'Relax and unwind with color',
      'descAr': 'استرخي وهدّئي بالكِ بالألوان',
      'image': 'assets/images/game_calm_colors.png',
      'icon': Icons.palette_rounded,
      'badgeColor': const Color(0xFFC4B5FD),
    },
  ];

  final List<dynamic> _breathingList = [
    {
      'id': 'deep_calm_breath',
      'durationEn': '3 min',
      'durationAr': '3 د',
      'titleEn': 'Calm Breath',
      'titleAr': 'تنفس الهدوء',
      'descEn': 'Slow breathing to ease tension',
      'descAr': 'تنفس بطيء لتخفيف التوتر',
      'icon': Icons.air_rounded,
      'badgeColor': const Color(0xFF99F6E4),
    },
    {
      'id': 'box_breathing',
      'durationEn': '4 min',
      'durationAr': '4 د',
      'titleEn': 'Box Breathing',
      'titleAr': 'التنفس المربع',
      'descEn': 'Steady rhythm to center your mind',
      'descAr': 'إيقاع متوازن لتهدئة الذهن',
      'icon': Icons.crop_square_rounded,
      'badgeColor': const Color(0xFFBAE6FD),
    },
  ];

  final List<dynamic> _exercisesList = [
    {
      'id': 'grounding_exercise',
      'durationEn': '5 min',
      'durationAr': '5 د',
      'titleEn': 'Mindful Grounding',
      'titleAr': 'تمارين الحضور الذهني',
      'descEn': 'Reconnect with your surroundings',
      'descAr': 'تواصلي مع اللحظة من حولكِ',
      'icon': Icons.self_improvement_rounded,
      'badgeColor': const Color(0xFFDDD6FE),
    },
    {
      'id': 'release_tension',
      'durationEn': '4 min',
      'durationAr': '4 د',
      'titleEn': 'Gentle Release',
      'titleAr': 'إرخاء لطيف',
      'descEn': 'Light guided steps for relaxation',
      'descAr': 'خطوات خفيفة للاسترخاء',
      'icon': Icons.favorite_border_rounded,
      'badgeColor': const Color(0xFFFDE68A),
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkExerciseAccess();
  }

  Future<void> _checkExerciseAccess() async {
    final prefs = await SharedPreferences.getInstance();
    bool unlocked = false;
    for (final key in _kQuizPossibleKeys) {
      final val = prefs.get(key);
      if (val == true || val == 'true' || val == 1) {
        unlocked = true;
        break;
      }
    }
    if (!mounted) return;
    setState(() {
      _exercisesUnlocked = unlocked;
      _loadingState = false;
    });
  }

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  void _onSelectTab(ActivityTab tab) {
    setState(() {
      _selectedTab = tab;
    });
  }

  void _openItem(Map<String, dynamic> item) {
    if (_selectedTab == ActivityTab.games) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => GameScreen(gameData: item)),
      );
    } else if (_selectedTab == ActivityTab.breathing) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BreathingScreen(activityData: item)),
      );
    } else {
      if (!_exercisesUnlocked) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _tr(
                'Exercises unlock based on your assessment status.',
                'التمارين تُفتح حسب حالتكِ بعد إتمام التقييم.',
              ),
            ),
          ),
        );
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ExercisesScreen(activityData: item)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bg =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF7FAFA);
    final Color cardBg =
        isDark ? const Color(0xFF1E293B) : const Color(0xFFF2F6F6);
    final Color fg =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1A2538);
    final Color muted =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color teal = const Color(0xFF0D8A7E);

    final List<dynamic> currentItems =
        _selectedTab == ActivityTab.games
            ? _gamesList
            : (_selectedTab == ActivityTab.breathing
                ? _breathingList
                : _exercisesList);

    final String actionLabel = _selectedTab == ActivityTab.games
        ? _tr('Play', 'ابدئي')
        : _tr('Start', 'ابدئي');

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Stack(
            children: [
              _loadingState
                  ? Center(child: CircularProgressIndicator(color: teal))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                _tr('Activities', 'الأنشطة'),
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: fg,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.cloud_outlined,
                                color: fg,
                                size: 22,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _tr(
                              'Take a little time for yourself.',
                              'خذي وقتاً بسيطاً لنفسكِ.',
                            ),
                            style: TextStyle(
                              fontSize: 15,
                              color: muted,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
 children: [
    Expanded(
      child: _buildCategoryPill(
        label: _tr('Games', 'الألعاب'),
        selected: _selectedTab == ActivityTab.games,
        locked: false,
        teal: teal,
        fg: fg,
        onTap: () => _onSelectTab(ActivityTab.games),
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: _buildCategoryPill(
        label: _tr('Breathing', 'التنفس'),
        selected: _selectedTab == ActivityTab.breathing,
        locked: false,
        teal: teal,
        fg: fg,
        onTap: () => _onSelectTab(ActivityTab.breathing),
      ),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: _buildCategoryPill(
        label: _tr('Exercises', 'التمارين'),
        selected: _selectedTab == ActivityTab.exercises,
        locked: !_exercisesUnlocked,
        teal: teal,
        fg: fg,
        onTap: () => _onSelectTab(ActivityTab.exercises),
      ),
    ),
  ],
),
                          const SizedBox(height: 24),
                          if (_selectedTab == ActivityTab.exercises &&
                              !_exercisesUnlocked)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              margin: const EdgeInsets.only(bottom: 18),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: teal.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    color: teal,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _tr(
                                        'Exercises are unlocked based on your assessment status.',
                                        'قسم التمارين يُفتح حسب حالتكِ بعد إتمام التقييم.',
                                      ),
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        color: fg,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: currentItems.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 18,
                              childAspectRatio: 0.66,
                            ),
                            itemBuilder: (context, index) {
                              final item = currentItems[index];
                              final bool isLocked =
                                  _selectedTab == ActivityTab.exercises &&
                                      !_exercisesUnlocked;
                              return _buildActivityTile(
                                item: item,
                                isAr: isAr,
                                cardBg: cardBg,
                                fg: fg,
                                muted: muted,
                                teal: teal,
                                actionLabel: actionLabel,
                                isLocked: isLocked,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
              Positioned(
                right: isAr ? null : 18,
                left: isAr ? 18 : null,
                bottom: 14,
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AiChatScreen()),
                  ),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF133A3A)
                          : const Color(0xFFE6F4F4),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/splash_character.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.auto_awesome_rounded,
                          color: teal,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 1,
          type: BottomNavigationBarType.fixed,
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          selectedItemColor: teal,
          unselectedItemColor: muted,
          onTap: (int i) {
            if (i == 1) return;
            Widget? next;
            if (i == 0) next = const HomeScreen();
            if (i == 2) next = const JournalScreen();
            if (i == 3) next = const DashboardScreen();
            if (i == 4) next = const ProfileScreen();
            if (next != null) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => next!),
              );
            }
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home_rounded),
              label: _tr('Home', 'الرئيسية'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.auto_awesome_outlined),
              activeIcon: const Icon(Icons.auto_awesome_rounded),
              label: _tr('Activity', 'الأنشطة'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined),
              activeIcon: const Icon(Icons.menu_book_rounded),
              label: _tr('Journal', 'اليوميات'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined),
              activeIcon: const Icon(Icons.bar_chart_rounded),
              label: _tr('Dashboard', 'اللوحة'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person_rounded),
              label: _tr('Profile', 'حسابي'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryPill({
  required String label,
  required bool selected,
  required bool locked,
  required Color teal,
  required Color fg,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: selected ? teal : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? Colors.white : fg,
                ),
              ),
              if (locked) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.lock_outline_rounded,
                  size: 13,
                  color: selected ? Colors.white : fg.withValues(alpha: 0.65),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildActivityTile({
    required Map<String, dynamic> item,
    required bool isAr,
    required Color cardBg,
    required Color fg,
    required Color muted,
    required Color teal,
    required String actionLabel,
    required bool isLocked,
  }) {
    final String duration = isAr ? item['durationAr'] : item['durationEn'];
    final String title = isAr ? item['titleAr'] : item['titleEn'];
    final String desc = isAr ? item['descAr'] : item['descEn'];
    final String? imagePath = item['image'] as String?;
    final Color badgeColor = item['badgeColor'] as Color? ?? teal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.access_time_rounded, size: 13, color: muted),
            const SizedBox(width: 4),
            Text(
              duration,
              style: TextStyle(
                fontSize: 12,
                color: muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 112,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: badgeColor.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: imagePath != null
                    ? Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          item['icon'] as IconData? ?? Icons.sports_esports_rounded,
                          size: 38,
                          color: teal,
                        ),
                      )
                    : Icon(
                        item['icon'] as IconData? ?? Icons.air_rounded,
                        size: 38,
                        color: teal,
                      ),
              ),
            ),
          ),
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
        Text(
          desc,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            color: muted,
            height: 1.3,
          ),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 36,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isLocked ? muted.withValues(alpha: 0.35) : teal,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: () => _openItem(item),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isLocked
                      ? Icons.lock_outline_rounded
                      : Icons.play_arrow_rounded,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  isLocked ? _tr('Locked', 'مغلق') : actionLabel,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}