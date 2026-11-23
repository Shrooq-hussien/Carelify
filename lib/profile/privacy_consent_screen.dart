import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrivacyConsentScreen extends StatefulWidget {
  const PrivacyConsentScreen({super.key});

  @override
  State<PrivacyConsentScreen> createState() => _PrivacyConsentScreenState();
}

class _PrivacyConsentScreenState extends State<PrivacyConsentScreen> {
  bool _analyticsData = true;
  bool _aiDataProcessing = true;
  bool _shareHealthData = false;
  bool _appLock = false;
  bool _crashReports = true;

  @override
  void initState() {
    super.initState();
    _loadPrivacySettings();
  }

  Future<void> _loadPrivacySettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _analyticsData = prefs.getBool('privacy_analytics') ?? true;
      _aiDataProcessing = prefs.getBool('privacy_ai_processing') ?? true;
      _shareHealthData = prefs.getBool('privacy_share_health') ?? false;
      _appLock = prefs.getBool('privacy_app_lock') ?? false;
      _crashReports = prefs.getBool('privacy_crash_reports') ?? true;
    });
  }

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
          isAr ? 'الخصوصية والموافقة' : 'Privacy & Consent',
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // نص توضيحي أعلى الصفحة
              Text(
                isAr
                    ? 'خصوصيتك هي أولويتنا القصوى. قم بضبط كيفية التعامل مع بياناتك الشخصية.'
                    : 'Your privacy is our highest priority. Configure how your personal information is handled.',
                style: TextStyle(fontSize: 13, color: subTextColor, height: 1.4),
              ),

              const SizedBox(height: 20),

              // كارت الخيارات الرئيسي
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    // 1. Analytics & Usage Data
                    _buildPrivacyTile(
                      icon: Icons.analytics_outlined,
                      iconBgColor: isDark ? const Color(0xFF1A2B4C) : const Color(0xFFE8F0FE),
                      iconColor: const Color(0xFF3B82F6),
                      title: isAr ? 'تحليلات الاستخدام' : 'Analytics & Usage Data',
                      subtitle: isAr
                          ? 'السماح لـ Carelify بتجميع بيانات استخدام التطبيق المجهولة لتحسين الأداء'
                          : 'Allow Carelify to aggregate anonymous app usage data to improve features',
                      value: _analyticsData,
                      onChanged: (val) {
                        setState(() => _analyticsData = val);
                        _toggleSetting('privacy_analytics', val);
                      },
                      textColor: textColor,
                      subTextColor: subTextColor,
                    ),

                    Divider(height: 1, color: borderColor),

                    // 2. AI Model Processing
                    _buildPrivacyTile(
                      icon: Icons.psychology_outlined,
                      iconBgColor: isDark ? const Color(0xFF133A3A) : const Color(0xFFE2F1F1),
                      iconColor: const Color(0xFF139A9A),
                      title: isAr ? 'معالجة نموذج الذكاء الاصطناعي' : 'AI Processing Consent',
                      subtitle: isAr
                          ? 'السماح لنماذج الذكاء الاصطناعي بمعالجة سجلاتك النفسية لتقديم توصيات مخصصة'
                          : 'Permit AI models to process mood logs to generate personalized insights',
                      value: _aiDataProcessing,
                      onChanged: (val) {
                        setState(() => _aiDataProcessing = val);
                        _toggleSetting('privacy_ai_processing', val);
                      },
                      textColor: textColor,
                      subTextColor: subTextColor,
                    ),

                    Divider(height: 1, color: borderColor),

                    // 3. Share Health Data with Clinician
                    _buildPrivacyTile(
                      icon: Icons.medical_services_outlined,
                      iconBgColor: isDark ? const Color(0xFF3A2B13) : const Color(0xFFFEF3C7),
                      iconColor: const Color(0xFFF59E0B),
                      title: isAr ? 'مشاركة البيانات مع المعالج' : 'Share Health Data',
                      subtitle: isAr
                          ? 'منح إذن الوصول لمعالجك النفسي المربوط بالحساب لمتابعة تقاريرك'
                          : 'Grant reading access to connected doctor to monitor your wellbeing',
                      value: _shareHealthData,
                      onChanged: (val) {
                        setState(() => _shareHealthData = val);
                        _toggleSetting('privacy_share_health', val);
                      },
                      textColor: textColor,
                      subTextColor: subTextColor,
                    ),

                    Divider(height: 1, color: borderColor),

                    // 4. App Lock / Biometric Auth (إضافة مقترحة)
                    _buildPrivacyTile(
                      icon: Icons.fingerprint_rounded,
                      iconBgColor: isDark ? const Color(0xFF3A1F2D) : const Color(0xFFFDE8E8),
                      iconColor: const Color(0xFFE11D48),
                      title: isAr ? 'قفل التطبيق (البصمة/الوجه)' : 'App Lock & Biometrics',
                      subtitle: isAr
                          ? 'طلب البصمة أو الرمز السري فور فتح التطبيق لحماية خصوصيتك'
                          : 'Require fingerprint or passcode when opening Carelify',
                      value: _appLock,
                      onChanged: (val) {
                        setState(() => _appLock = val);
                        _toggleSetting('privacy_app_lock', val);
                      },
                      textColor: textColor,
                      subTextColor: subTextColor,
                    ),

                    Divider(height: 1, color: borderColor),

                    // 5. Crash Reports (إضافة مقترحة)
                    _buildPrivacyTile(
                      icon: Icons.bug_report_outlined,
                      iconBgColor: isDark ? const Color(0xFF133A2D) : const Color(0xFFE6F4EA),
                      iconColor: const Color(0xFF10B981),
                      title: isAr ? 'إرسال تقارير الأعطال' : 'Send Crash Reports',
                      subtitle: isAr
                          ? 'مشاركة معلومات الأخطاء المجهولة تلقائياً للمساعدة في إصلاح المشاكل'
                          : 'Automatically send anonymous crash logs to help fix bugs',
                      value: _crashReports,
                      onChanged: (val) {
                        setState(() => _crashReports = val);
                        _toggleSetting('privacy_crash_reports', val);
                      },
                      textColor: textColor,
                      subTextColor: subTextColor,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // رابط سياسة الخصوصية
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    // فتح صفحة أو نافذة سياسة الخصوصية الكاملة
                  },
                  icon: const Icon(Icons.description_outlined, size: 18, color: Color(0xFF139A9A)),
                  label: Text(
                    isAr ? 'قراءة سياسة الخصوصية الكاملة' : 'Read Full Privacy Policy',
                    style: const TextStyle(
                      color: Color(0xFF139A9A),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyTile({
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
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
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