import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../activities/activity_screen.dart';
import '../ai/ai_screen.dart';
import '../assessment/assessment_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import 'journal_password_screen.dart';
import 'my_journal_screen.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  static const String _kQuizCompletedKey = 'assessment_quiz_completed_v1';
  static const String _kJournalPrivacyDoneKey = 'journal_privacy_setup_done_v1';
  static const String _kJournalHasPasswordKey = 'journal_has_password_v1';

  static const List<String> _kQuizPossibleKeys = [
    'assessment_quiz_completed_v1',
    'quiz_completed',
    'is_quiz_completed',
    'assessment_completed',
    'completed_assessment',
    'has_completed_quiz',
  ];

  bool _isLoading = true;
  bool _quizCompleted = false;
  bool _privacySetupDone = false;
  bool _hasPassword = false;
  bool _isLockedSelected = true;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _checkGateState();
  }

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  bool _readQuizDone(SharedPreferences prefs) {
    for (final key in _kQuizPossibleKeys) {
      final val = prefs.get(key);
      if (val == true || val == 'true' || val == 1) {
        return true;
      }
    }
    return false;
  }

  Future<void> _checkGateState() async {
  final prefs = await SharedPreferences.getInstance();
  final quizDone = _readQuizDone(prefs);
  final privacyDone = prefs.getBool(_kJournalPrivacyDoneKey) ?? false;
  final hasPass = prefs.getBool(_kJournalHasPasswordKey) ?? false;

  if (!mounted) return;
  setState(() {
    _quizCompleted = quizDone;
    _privacySetupDone = privacyDone;
    _hasPassword = hasPass;
    _isLoading = false;
  });

  if (_quizCompleted && _privacySetupDone && !_navigated) {
    _navigated = true;
    await _goToJournalDestination();
  }
}

Future<void> _goToJournalDestination() async {
  if (!mounted) return;
  final prefs = await SharedPreferences.getInstance();
  final hasPass = prefs.getBool(_kJournalHasPasswordKey) ?? false;

  if (!mounted) return;
  final Widget destination = hasPass
      ? const JournalPasswordScreen(isSetupMode: false)
      : const MyJournalScreen();

  await Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => destination),
  );
}

  Future<void> _continuePrivacyChoice() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kJournalPrivacyDoneKey, true);

    if (!mounted || _navigated) return;
    _navigated = true;

    if (_isLockedSelected) {
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const JournalPasswordScreen(isSetupMode: true),
        ),
      );
    } else {
      await prefs.setBool(_kJournalHasPasswordKey, false);
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MyJournalScreen()),
      );
    }
  }

  void _handleBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  Widget _buildBottomNav(
    BuildContext context,
    Color cardColor,
    Color subTextColor,
  ) {
    final Color primaryTeal = const Color(0xFF0D8A7E);
    return BottomNavigationBar(
      currentIndex: 2,
      type: BottomNavigationBarType.fixed,
      backgroundColor: cardColor,
      selectedItemColor: primaryTeal,
      unselectedItemColor: subTextColor,
      onTap: (int index) {
        if (index == 2) return;
        Widget? target;
        if (index == 0) target = const HomeScreen();
        if (index == 1) target = const ActivityScreen();
        if (index == 3) target = const DashboardScreen();
        if (index == 4) target = const ProfileScreen();
        if (target != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => target!),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF6F9F9);
    final Color cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color textColor =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1B2A4A);
    final Color subTextColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color primaryTeal = const Color(0xFF0D8A7E);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgColor,
        body: Center(child: CircularProgressIndicator(color: primaryTeal)),
      );
    }

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              isAr ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
              color: textColor,
            ),
            onPressed: () => _handleBack(context),
          ),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: !_quizCompleted
                    ? _buildQuizGate(
                        context: context,
                        isDark: isDark,
                        cardColor: cardColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                        primaryTeal: primaryTeal,
                      )
                    : _buildPrivacySetup(
                        isDark: isDark,
                        cardColor: cardColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                        primaryTeal: primaryTeal,
                      ),
              ),
              Positioned(
                right: isAr ? null : 18,
                left: isAr ? 18 : null,
                bottom: 14,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AiChatScreen()),
                    );
                  },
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
                          color: primaryTeal,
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
        bottomNavigationBar: _buildBottomNav(context, cardColor, subTextColor),
      ),
    );
  }

  Widget _buildQuizGate({
    required BuildContext context,
    required bool isDark,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryTeal,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF133A3A)
                      : const Color(0xFFE5F2F2),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.fact_check_outlined,
                  color: primaryTeal,
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _tr('Complete the quiz first', 'أكملي الاختبار أولاً'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _tr(
                  'Please answer the assessment questions before opening your journal.',
                  'يرجى الإجابة على أسئلة التقييم قبل فتح اليوميات الخاصة بكِ.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: subTextColor,
                ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryTeal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AssessmentScreen(),
                      ),
                    );
                    final prefs = await SharedPreferences.getInstance();
                    if (result == true) {
                      await prefs.setBool(_kQuizCompletedKey, true);
                    }
                    if (!mounted) return;
                    await _checkGateState();
                  },
                  child: Text(
                    _tr('Start Quiz Now', 'ابدئي الاختبار الآن'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacySetup({
    required bool isDark,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryTeal,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          _tr('Journal Privacy', 'خصوصية اليوميات'),
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _tr(
            'Choose how you would like to protect your personal entries.',
            'اختاري كيف تودين حماية تدويناتكِ الشخصية.',
          ),
          style: TextStyle(fontSize: 14, height: 1.45, color: subTextColor),
        ),
        const SizedBox(height: 28),
        _privacyOptionCard(
          isDark: isDark,
          cardColor: cardColor,
          textColor: textColor,
          subTextColor: subTextColor,
          primaryTeal: primaryTeal,
          selected: _isLockedSelected,
          icon: Icons.lock_outline_rounded,
          title: _tr('Lock with Password', 'قفل بكلمة مرور'),
          subtitle: _tr(
            'Require a password whenever you open your journal.',
            'طلب كلمة مرور في كل مرة تفتحين فيها اليوميات.',
          ),
          onTap: () => setState(() => _isLockedSelected = true),
        ),
        const SizedBox(height: 16),
        _privacyOptionCard(
          isDark: isDark,
          cardColor: cardColor,
          textColor: textColor,
          subTextColor: subTextColor,
          primaryTeal: primaryTeal,
          selected: !_isLockedSelected,
          icon: Icons.lock_open_rounded,
          title: _tr('No Password', 'بدون كلمة مرور'),
          subtitle: _tr(
            'Open your journal directly without entering a password.',
            'فتح اليوميات مباشرة دون إدخال كلمة مرور.',
          ),
          onTap: () => setState(() => _isLockedSelected = false),
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryTeal,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            onPressed: _continuePrivacyChoice,
            child: Text(
              _tr('Continue', 'متابعة'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 84),
      ],
    );
  }

  Widget _privacyOptionCard({
    required bool isDark,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
    required Color primaryTeal,
    required bool selected,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final Color activeBorder = selected
        ? primaryTeal
        : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: activeBorder, width: selected ? 1.8 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: selected
                    ? primaryTeal.withValues(alpha: 0.14)
                    : (isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFF1F5F9)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: selected ? primaryTeal : subTextColor,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: subTextColor),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? primaryTeal : subTextColor,
            ),
          ],
        ),
      ),
    );
  }
}