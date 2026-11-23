import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // حالات مفاتيح التنبيهات
  bool _dailyMood = true;
  bool _activityReminders = true;
  bool _weeklySummary = true;
  bool _clinicianMessages = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  // تحميل الإعدادات المحفوظة
  Future<void> _loadNotificationSettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _dailyMood = prefs.getBool('notif_daily_mood') ?? true;
      _activityReminders = prefs.getBool('notif_activity') ?? true;
      _weeklySummary = prefs.getBool('notif_weekly_summary') ?? true;
      _clinicianMessages = prefs.getBool('notif_clinician') ?? true;
    });
  }

  // حفظ إعداد معين فور تغييره
  Future<void> _toggleSetting(String key, bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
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
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isAr ? 'الإشعارات' : 'Notifications',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                // 1. Daily Mood Check-in
                _buildNotificationTile(
                  icon: Icons.access_time_rounded,
                  iconBgColor: isDark ? const Color(0xFF3A1F2D) : const Color(0xFFFDE8E8),
                  iconColor: const Color(0xFFE11D48),
                  title: isAr ? 'تسجيل المزاج اليومي' : 'Daily Mood Check-in',
                  subtitle: isAr
                      ? 'احصل على تذكير لتسجيل mood اليوم وتدوين أفكارك'
                      : 'Get reminded to log your daily mood and journal',
                  value: _dailyMood,
                  onChanged: (val) {
                    setState(() => _dailyMood = val);
                    _toggleSetting('notif_daily_mood', val);
                  },
                  textColor: textColor,
                  subTextColor: subTextColor,
                ),

                Divider(height: 1, color: borderColor),

                // 2. Activity Reminders
                _buildNotificationTile(
                  icon: Icons.directions_run_rounded,
                  iconBgColor: isDark ? const Color(0xFF133A2D) : const Color(0xFFE6F4EA),
                  iconColor: const Color(0xFF10B981),
                  title: isAr ? 'تذكيرات الأنشطة' : 'Activity Reminders',
                  subtitle: isAr
                      ? 'تلقَّ تنبيهات لمواعيد جلسات التأمل والأنشطة المجدولة'
                      : 'Receive prompts for scheduled mindfulness sessions',
                  value: _activityReminders,
                  onChanged: (val) {
                    setState(() => _activityReminders = val);
                    _toggleSetting('notif_activity', val);
                  },
                  textColor: textColor,
                  subTextColor: subTextColor,
                ),

                Divider(height: 1, color: borderColor),

                // 3. Weekly Summary Report
                _buildNotificationTile(
                  icon: Icons.bar_chart_rounded,
                  iconBgColor: isDark ? const Color(0xFF1A2B4C) : const Color(0xFFE8F0FE),
                  iconColor: const Color(0xFF3B82F6),
                  title: isAr ? 'التقرير الأسبوعي' : 'Weekly Summary Report',
                  subtitle: isAr
                      ? 'احصل على ملخص لأدائك واستمراريتك كل يوم أحد'
                      : 'Get an overview of your mental wellness streak every Sunday',
                  value: _weeklySummary,
                  onChanged: (val) {
                    setState(() => _weeklySummary = val);
                    _toggleSetting('notif_weekly_summary', val);
                  },
                  textColor: textColor,
                  subTextColor: subTextColor,
                ),

                Divider(height: 1, color: borderColor),

                // 4. Clinician Messages
                _buildNotificationTile(
                  icon: Icons.chat_bubble_outline_rounded,
                  iconBgColor: isDark ? const Color(0xFF3A2B13) : const Color(0xFFFEF3C7),
                  iconColor: const Color(0xFFF59E0B),
                  title: isAr ? 'رسائل المعالج/الطبيب' : 'Clinician Messages',
                  subtitle: isAr
                      ? 'تلقَّ تنبيهات فورية عندما يرسل لك طبيبك المتابع تحديثاً'
                      : 'Receive alerts when your connected doctor sends a update',
                  value: _clinicianMessages,
                  onChanged: (val) {
                    setState(() => _clinicianMessages = val);
                    _toggleSetting('notif_clinician', val);
                  },
                  textColor: textColor,
                  subTextColor: subTextColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ودجت بناء عنصر الإشعار مع Switch
  Widget _buildNotificationTile({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color textColor,
    required Color subTextColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // الأيقونة الملونة
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),

          // النصوص
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: subTextColor,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // زر الـ Switch
          Switch.adaptive(
            value: value,
            activeColor: const Color(0xFF139A9A),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}