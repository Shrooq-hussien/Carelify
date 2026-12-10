import 'package:carelify/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../activities/activity_screen.dart';
import '../journal/journal_screen.dart';
import '../dashboard/dashboard_screen.dart';
// استيراد الشاشات الفرعية
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'notifications_screen.dart';
import 'privacy_consent_screen.dart';
import 'connected_clinician_screen.dart';
import 'my_data_screen.dart';
import 'about_carelify_screen.dart';
import 'emergency_help_screen.dart';
import '../auth/login_screen.dart';
import '../main.dart'; // لاستدعاء themeNotifier و localeNotifier

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _displayName = 'Carelify user';
  String _email = '';

  // التفضيلات والحالات
  bool _isEnglish = true;
  bool _isDarkMode = false;
  bool _isAppSoundOn = true;
  double _volumeValue = 60;

  // تحديد التبويب المختار في الشريط السفلي (3 = Profile)
  int _selectedIndex = 3;

  @override
  void initState() {
    super.initState();
    _loadPreferencesAndProfile();
  }

  // تحميل التفضيلات والبيانات الشخصية
  Future<void> _loadPreferencesAndProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    bool savedDark = prefs.getBool('is_dark_mode') ?? false;
    String savedLang = prefs.getString('language_code') ?? 'en';
    String? savedEmail = prefs.getString('user_name') ?? prefs.getString('email');
    String? firstName = prefs.getString('first_name');
    String? lastName = prefs.getString('last_name');

    setState(() {
      _isDarkMode = savedDark;
      _isEnglish = (savedLang == 'en');

      if (savedEmail != null && savedEmail.isNotEmpty) {
        _email = savedEmail;
      }
      if (firstName != null && lastName != null) {
        _displayName = '$firstName $lastName';
      } else if (savedEmail != null && savedEmail.contains('@')) {
        String rawName = savedEmail.split('@').first;
        _displayName = rawName.isEmpty
            ? _displayName
            : '${rawName[0].toUpperCase()}${rawName.substring(1)}';
      }
    });
  }

  // قاموس النصوص للترجمة الفورية
  String _tr(String en, String ar) => _isEnglish ? en : ar;

  @override
  Widget build(BuildContext context) {
    // ألوان الـ Dark Mode الديناميكية
    final backgroundColor = _isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final cardColor = _isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    final textColor = _isDarkMode ? Colors.white : const Color(0xFF1B365D);
    final subTextColor = _isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final borderColor = _isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final dividerColor = _isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9);

    return Directionality(
      textDirection: _isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,

        // 1. شريط العنوان العلوي مع زر الرجوع
        appBar: AppBar(
          elevation: 0,
          backgroundColor: cardColor,
          leading: IconButton(
            icon: Icon(
              _isEnglish ? Icons.arrow_back_ios_new : Icons.arrow_forward_ios,
              color: textColor,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _tr('My Profile', 'الملف الشخصي'),
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              children: [
                // الصورة الشخصية والاسم
                Center(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFE2F1F1),
                              border: Border.all(color: cardColor, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/splash_character.png',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.person,
                                  size: 55,
                                  color: Color(0xFF139A9A),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE2F1F1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit_outlined, color: Color(0xFF139A9A), size: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _displayName,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
                      ),
                      const SizedBox(height: 2),
                      Text(_email, style: TextStyle(fontSize: 13, color: subTextColor)),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _isDarkMode ? const Color(0xFF1E3A3A) : const Color(0xFFEDF7F7),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        onPressed: () async {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                          );
                          if (updated == true) _loadPreferencesAndProfile();
                        },
                        icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF139A9A)),
                        label: Text(
                          _tr('Edit Profile', 'تعديل الملف'),
                          style: const TextStyle(color: Color(0xFF139A9A), fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 2. إعدادات الحساب (Account Settings)
                _buildSectionHeader(_tr('Account Settings', 'إعدادات الحساب'), subTextColor),
                _buildCardGroup(cardColor, borderColor, [
                  _buildListRow(
                    icon: Icons.person_outline,
                    iconColor: const Color(0xFF10B981),
                    title: _tr('Edit Profile', 'تعديل الملف الشخصي'),
                    textColor: textColor,
                    onTap: () async {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                      );
                      if (updated == true) _loadPreferencesAndProfile();
                    },
                  ),
                  Divider(height: 1, color: dividerColor),
                  _buildListRow(
                    icon: Icons.key_outlined,
                    iconColor: const Color(0xFFF59E0B),
                    title: _tr('Change Password', 'تغيير كلمة المرور'),
                    textColor: textColor,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
                    ),
                  ),
                ]),

                const SizedBox(height: 20),

                // 3. التفضيلات (Preferences)
                _buildSectionHeader(_tr('Preferences', 'التفضيلات'), subTextColor),
                _buildCardGroup(cardColor, borderColor, [
                  // تبديل اللغة (EN / عربي)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        _buildIconBox(Icons.language_rounded, const Color(0xFF3B82F6)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            _tr('Language', 'اللغة'),
                            style: TextStyle(fontWeight: FontWeight.w600, color: textColor, fontSize: 15),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: _isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  setState(() => _isEnglish = true);
                                  localeNotifier.value = const Locale('en');
                                  SharedPreferences prefs = await SharedPreferences.getInstance();
                                  await prefs.setString('language_code', 'en');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _isEnglish ? const Color(0xFF139A9A) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    'EN',
                                    style: TextStyle(
                                      color: _isEnglish ? Colors.white : subTextColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () async {
                                  setState(() => _isEnglish = false);
                                  localeNotifier.value = const Locale('ar');
                                  SharedPreferences prefs = await SharedPreferences.getInstance();
                                  await prefs.setString('language_code', 'ar');
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: !_isEnglish ? const Color(0xFF139A9A) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    'عربي',
                                    style: TextStyle(
                                      color: !_isEnglish ? Colors.white : subTextColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),

                  // Dark Mode Switch
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Row(
                      children: [
                        _buildIconBox(Icons.nightlight_outlined, const Color(0xFF6366F1)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            _tr('Dark Mode', 'الوضع الداكن'),
                            style: TextStyle(fontWeight: FontWeight.w600, color: textColor, fontSize: 15),
                          ),
                        ),
                        Switch(
                          value: _isDarkMode,
                          activeTrackColor: const Color(0xFF139A9A),
                          onChanged: (val) async {
                            setState(() => _isDarkMode = val);
                            themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                            SharedPreferences prefs = await SharedPreferences.getInstance();
                            await prefs.setBool('is_dark_mode', val);
                          },
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),

                  // App Sound & Slider
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _buildIconBox(Icons.volume_up_outlined, const Color(0xFF10B981)),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                _tr('App Sound', 'أصوات التطبيق'),
                                style: TextStyle(fontWeight: FontWeight.w600, color: textColor, fontSize: 15),
                              ),
                            ),
                            Switch(
                              value: _isAppSoundOn,
                              activeTrackColor: const Color(0xFF139A9A),
                              onChanged: (val) => setState(() => _isAppSoundOn = val),
                            ),
                          ],
                        ),
                        if (_isAppSoundOn) ...[
                          Row(
                            children: [
                              const SizedBox(width: 48),
                              Text(_tr('Volume', 'مستوى الصوت'), style: TextStyle(color: subTextColor, fontSize: 12)),
                              Expanded(
                                child: Slider(
                                  value: _volumeValue,
                                  min: 0,
                                  max: 100,
                                  activeColor: const Color(0xFF139A9A),
                                  inactiveColor: _isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                  onChanged: (val) => setState(() => _volumeValue = val),
                                ),
                              ),
                              Text('${_volumeValue.toInt()}', style: TextStyle(color: subTextColor, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          )
                        ],
                      ],
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),

                  // الإشعارات
                  _buildListRow(
                    icon: Icons.notifications_none_rounded,
                    iconColor: const Color(0xFFEC4899),
                    title: _tr('Notifications', 'الإشعارات والتنبيهات'),
                    textColor: textColor,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                    ),
                  ),
                ]),

                const SizedBox(height: 20),

                // 4. الخصوصية والدعم (Privacy & Support)
                _buildSectionHeader(_tr('Privacy & Support', 'الخصوصية والدعم'), subTextColor),
                _buildCardGroup(cardColor, borderColor, [
                  _buildListRow(
                    icon: Icons.shield_outlined,
                    iconColor: const Color(0xFF8B5CF6),
                    title: _tr('Privacy & Consent', 'الخصوصية والأذونات'),
                    textColor: textColor,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PrivacyConsentScreen()),
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _buildListRow(
                    icon: Icons.medical_services_outlined,
                    iconColor: const Color(0xFFF59E0B),
                    title: _tr('Connected Clinician', 'الطبيب المعالج'),
                    textColor: textColor,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ConnectedClinicianScreen()),
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _buildListRow(
                    icon: Icons.dns_outlined,
                    iconColor: const Color(0xFF3B82F6),
                    title: _tr('My Data', 'بياناتي'),
                    textColor: textColor,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MyDataScreen()),
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),
                  _buildListRow(
                    icon: Icons.info_outline_rounded,
                    iconColor: const Color(0xFF0EA5E9),
                    title: _tr('About Carelify & AI', 'عن Carelify والذكاء الاصطناعي'),
                    textColor: textColor,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AboutCarelifyScreen()),
                    ),
                  ),
                  Divider(height: 1, color: dividerColor),

                  // زر الطوارئ
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    tileColor: _isDarkMode ? const Color(0xFF3D1A1A) : const Color(0xFFFEF2F2),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEE2E2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.support_outlined, color: Colors.redAccent, size: 20),
                    ),
                    title: Text(
                      _tr('I need help now', 'أحتاج مساعدة فوراَ'),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 15),
                    ),
                    trailing: Icon(
                      _isEnglish ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
                      size: 16,
                      color: Colors.redAccent,
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const EmergencyHelpScreen()),
                    ),
                  ),
                ]),

                const SizedBox(height: 28),

                // 5. زر تسجيل الخروج
                SizedBox(
                  width: 200,
                  height: 46,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _isDarkMode ? const Color(0xFF3D1A1A) : const Color(0xFFFEF2F2),
                      side: const BorderSide(color: Color(0xFFFEE2E2)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
                    ),
                    onPressed: () async {
                      SharedPreferences prefs = await SharedPreferences.getInstance();
                      await prefs.clear();
                      if (!context.mounted) return;
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 18),
                    label: Text(
                      _tr('Sign Out', 'تسجيل الخروج'),
                      style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),

        // 3. شريط التنقل السفلي (Bottom Navigation Bar)
     bottomNavigationBar: BottomNavigationBar(
  currentIndex: _selectedIndex,
  onTap: (index) {
    setState(() => _selectedIndex = index);
    if (index == 4) {
      // Profile
    } else if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const ActivityScreen()));
    } else if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const JournalScreen()));
    } else if (index == 3) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const DashboardScreen()));
    } else if (index == 0) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    }
  },
  type: BottomNavigationBarType.fixed,
  backgroundColor: cardColor,
  selectedItemColor: const Color(0xFF139A9A),
  unselectedItemColor: subTextColor,
  items: [
    BottomNavigationBarItem(
      icon: const Icon(Icons.home_outlined),
      label: _tr('Home', 'الرئيسية'),
    ),
    BottomNavigationBarItem(
      icon: const Icon(Icons.auto_awesome_mosaic_outlined),
      label: _tr('Activity', 'الأنشطة'),
    ),
    BottomNavigationBarItem(
      icon: const Icon(Icons.book_outlined),
      label: _tr('Journal', 'اليوميات'),
    ),
    BottomNavigationBarItem(
      icon: const Icon(Icons.bar_chart_rounded),
      label: _tr('Dashboard', 'اللوحة'),
    ),
    BottomNavigationBarItem(
      icon: const Icon(Icons.person_outline),
      label: _tr('Profile', 'حسابي'),
    ),
  ],
),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          title,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textColor),
        ),
      ),
    );
  }

  Widget _buildCardGroup(Color cardColor, Color borderColor, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildListRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: _buildIconBox(icon, iconColor),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: textColor, fontSize: 15)),
      trailing: Icon(
        _isEnglish ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
        size: 16,
        color: const Color(0xFF94A3B8),
      ),
      onTap: onTap,
    );
  }

  Widget _buildIconBox(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}