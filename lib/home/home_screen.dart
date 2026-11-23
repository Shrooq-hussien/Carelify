import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../assessment/assessment_screen.dart';

import '../activities/activity_screen.dart';
import '../journal/journal_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';
import '../ai/ai_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'روان';
  int _selectedMoodIndex = 1;
  int _sleepHours = 7;
  final TextEditingController _noteController = TextEditingController();

  bool _hasCompletedAssessment = false;
  bool _isCheckedInToday = false;
  int _streakCount = 7;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserData();
  }

  // دالة مساعدة للترجمة التلقائية بين العربية والإنجليزية
  String _tr(String en, String ar) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? savedName = prefs.getString('user_name') ?? prefs.getString('email');
    String displayName = 'روان';

    if (savedName != null && savedName.isNotEmpty) {
      if (savedName.contains('@')) {
        String rawPrefix = savedName.split('@').first;
        displayName = rawPrefix[0].toUpperCase() + rawPrefix.substring(1);
      } else {
        displayName = savedName;
      }
    }

    String todayKey = DateTime.now().toIso8601String().split('T').first;
    bool checkedIn = prefs.getBool('check_in_$todayKey') ?? false;
    
    // التحقق من مفتاح إتمام الاختبار
    bool assessmentDone = prefs.getBool('hasCompletedAssessment') ?? prefs.getBool('has_completed_assessment') ?? false;
    int streak = prefs.getInt('streak_count') ?? 7;

    setState(() {
      _userName = displayName;
      _isCheckedInToday = checkedIn;
      _hasCompletedAssessment = assessmentDone;
      _streakCount = streak;
    });

    // إذا لم يكمل الاختبار، نعرض الديالوج مرة واحدة فقط
    if (!assessmentDone) {
      bool hasShownPrompt = prefs.getBool('hasShownAssessmentPrompt') ?? false;
      if (!hasShownPrompt && mounted) {
        await prefs.setBool('hasShownAssessmentPrompt', true);
        _showAssessmentPromptDialog();
      }
    }
  }

  Future<void> _saveCheckIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String todayKey = DateTime.now().toIso8601String().split('T').first;

    await prefs.setBool('check_in_$todayKey', true);
    await prefs.setInt('streak_count', _streakCount + 1);

    setState(() {
      _isCheckedInToday = true;
      _streakCount += 1;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_tr('Check-in saved. Thank you for showing up.', 'تم حفظ تسجيل الحالة. شكراً لاهتمامك بنفسك.')),
        backgroundColor: const Color(0xFF139A9A),
      ),
    );
  }

  void _showAssessmentPromptDialog() {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final bool isDark = Theme.of(context).brightness == Brightness.dark;
        final Color dialogTextColor = isDark ? Colors.white : const Color(0xFF1B365D);

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF133A3A) : const Color(0xFFE2F1F1),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/splash_character.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.psychology,
                        size: 50,
                        color: Color(0xFF139A9A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  isAr ? 'التقييم الأولي' : 'Initial Assessment',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: dialogTextColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isAr
                      ? 'هل تحب البدء في التقييم الأولي الآن لتخصيص الأنشطة المناسبة لك؟'
                      : 'Would you like to start your initial assessment now to customize activities for you?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(23),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            isAr ? 'لاحقاً' : 'Later',
                            style: TextStyle(
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF139A9A),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(23),
                            ),
                          ),
                          onPressed: () async {
                            Navigator.pop(context);
                            // حفظ أنه تم إتمام الاختبار حتى يختفي
                            SharedPreferences prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('hasCompletedAssessment', true);
                            setState(() {
                              _hasCompletedAssessment = true;
                            });

                            if (!mounted) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AssessmentScreen(),
                              ),
                            ).then((_) => _loadUserData());
                          },
                          child: Text(
                            isAr ? 'ابدأ الآن' : 'Start Now',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final Color cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1B365D);
    final Color subTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAr ? 'صباح الخير،' : 'Good morning,',
              style: TextStyle(fontSize: 13, color: subTextColor, fontWeight: FontWeight.w500),
            ),
            Text(
              _userName,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                IconButton(
                  icon: Icon(Icons.notifications_none_outlined, color: textColor, size: 26),
                  onPressed: () {},
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. كارت الـ 7 Day Streak
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_streakCount ${_tr('Day Streak 🔥', 'أيام متتالية 🔥')}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _tr("You've been showing up for yourself.", "أنتِ تلتزمين بالعناية بنفسك باستمرار."),
                          style: TextStyle(color: subTextColor, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].asMap().entries.map((entry) {
                            int idx = entry.key;
                            String day = entry.value;
                            bool isChecked = idx < 6 || _isCheckedInToday;

                            return Column(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: isChecked ? const Color(0xFF139A9A) : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: isChecked
                                        ? null
                                        : Border.all(color: const Color(0xFF139A9A), width: 1.5),
                                  ),
                                  child: Center(
                                    child: isChecked
                                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                                        : Text(
                                            day,
                                            style: const TextStyle(
                                              color: Color(0xFF139A9A),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  day,
                                  style: TextStyle(
                                    color: subTextColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 2. كارت الاختبار المعلق (Pending Test) - يختفي تماماً إذا تم إكماله
                  if (!_hasCompletedAssessment) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF133A3A) : const Color(0xFFEDF7F7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF139A9A).withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF139A9A).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.assignment_outlined, color: Color(0xFF139A9A), size: 22),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _tr('PENDING TEST', 'تقييم معلق'),
                                style: const TextStyle(
                                  color: Color(0xFF139A9A),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _tr('Your self-check is waiting', 'اختبار تقييم الذات في انتظارك'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _tr(
                              'Complete it to unlock Activities and Journal, and get suggestions made for you.',
                              'أكمليه لفتح الأنشطة واليوميات، وللحصول على اقتراحات مخصصة لكِ.',
                            ),
                            style: TextStyle(color: subTextColor, fontSize: 13, height: 1.4),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF139A9A),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              onPressed: () async {
                                // بمجرد الضغط وإكمال الاختبار نخفيه نهائياً
                                SharedPreferences prefs = await SharedPreferences.getInstance();
                                await prefs.setBool('hasCompletedAssessment', true);
                                setState(() {
                                  _hasCompletedAssessment = true;
                                });

                                if (!mounted) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const AssessmentScreen()),
                                ).then((_) => _loadUserData());
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(_tr('Take the Test', 'إجراء الاختبار'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 3. كارت الشيك-إن
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: _isCheckedInToday
                        ? Row(
                            children: [
                              Container(
                                width: 45,
                                height: 45,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF139A9A),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check, color: Colors.white, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  _tr('Check-in saved. Thank you for showing up.', 'تم حفظ تسجيل الحالة اليومية بنجاح.'),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _tr('How are you feeling today?', 'كيف تشعرين اليوم؟'),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildMoodIcon(0, Icons.sentiment_very_satisfied, _tr('Great', 'رائع'), const Color(0xFF10B981), isDark),
                                  _buildMoodIcon(1, Icons.sentiment_satisfied, _tr('Good', 'جيد'), const Color(0xFF3B82F6), isDark),
                                  _buildMoodIcon(2, Icons.sentiment_neutral, _tr('Okay', 'عادي'), const Color(0xFFF59E0B), isDark),
                                  _buildMoodIcon(3, Icons.sentiment_dissatisfied, _tr('Low', 'منخفض'), const Color(0xFF6366F1), isDark),
                                  _buildMoodIcon(4, Icons.sentiment_very_dissatisfied, _tr('Heavy', 'متعب'), const Color(0xFFEF4444), isDark),
                                ],
                              ),
                              const SizedBox(height: 20),
                              TextField(
                                controller: _noteController,
                                style: TextStyle(color: textColor),
                                decoration: InputDecoration(
                                  hintText: _tr('Add a note (optional)', 'أضيفي ملاحظة (اختياري)'),
                                  hintStyle: TextStyle(color: subTextColor, fontSize: 14),
                                  filled: true,
                                  fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(color: borderColor),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(color: Color(0xFF139A9A), width: 1.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF133A3A) : const Color(0xFFEDF7F7),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.nightlight_outlined, color: Color(0xFF139A9A), size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _tr('Hours slept last night', 'ساعات النوم الليلة الماضية'),
                                        style: TextStyle(color: isDark ? Colors.white : const Color(0xFF334155), fontWeight: FontWeight.w500, fontSize: 14),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF139A9A)),
                                      onPressed: () {
                                        if (_sleepHours > 1) setState(() => _sleepHours--);
                                      },
                                    ),
                                    Text(
                                      '$_sleepHours ${_tr('hrs', 'ساعات')}',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 15),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, color: Color(0xFF139A9A)),
                                      onPressed: () {
                                        if (_sleepHours < 14) setState(() => _sleepHours++);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF139A9A),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                  ),
                                  onPressed: _saveCheckIn,
                                  child: Text(_tr('Save check-in', 'حفظ الحالة'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                ),
                              ),
                            ],
                          ),
                  ),

                  const SizedBox(height: 20),

                  // 4. قسم Try Today
                  Text(
                    _tr('Try Today', 'جربي اليوم'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF133A3A) : const Color(0xFFE2F1F1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.air, color: Color(0xFF139A9A), size: 26),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _tr('2-Minute Breathing', 'تنفس لمدة دقيقتين'),
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _tr('A simple breathing exercise to help you slow down and reset.', 'تمرين تنفس بسيط لمساعدتك على الاسترخاء.'),
                                    style: TextStyle(fontSize: 12, color: subTextColor, height: 1.3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF139A9A),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
                            ),
                            onPressed: () {},
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_tr('Start Activity', 'ابدأ النشاط'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // الشخصية الكرتونية العائمة (تذهب لصفحة الـ AI الحقيقية)
            Positioned(
              right: 20,
              bottom: 16,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AiChatScreen()),
                  );
                },
                child: Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF133A3A) : const Color(0xFFE2F1F1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF139A9A).withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(8),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/splash_character.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.smart_toy,
                        color: Color(0xFF139A9A),
                        size: 32,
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
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          if (index == 0) {
            // Home
          } else if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ActivityScreen()));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const JournalScreen()));
          } else if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
          } else if (index == 4) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: cardColor,
        selectedItemColor: const Color(0xFF139A9A),
        unselectedItemColor: subTextColor,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: _tr('Home', 'الرئيسية')),
          BottomNavigationBarItem(icon: const Icon(Icons.auto_awesome_mosaic_outlined), label: _tr('Activity', 'الأنشطة')),
          BottomNavigationBarItem(icon: const Icon(Icons.book_outlined), label: _tr('Journal', 'اليوميات')),
          BottomNavigationBarItem(icon: const Icon(Icons.bar_chart_rounded), label: _tr('Dashboard', 'اللوحة')),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline), label: _tr('Profile', 'حسابي')),
        ],
      ),
    );
  }

  Widget _buildMoodIcon(int index, IconData icon, String label, Color color, bool isDark) {
    bool isSelected = _selectedMoodIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMoodIndex = index),
      child: Column(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: isSelected ? (isDark ? const Color(0xFF133A3A) : const Color(0xFFEDF7F7)) : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? const Color(0xFF139A9A) : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? const Color(0xFF139A9A) : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
            ),
          ),
        ],
      ),
    );
  }
}