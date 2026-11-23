import 'package:flutter/material.dart';

class AboutCarelifyScreen extends StatelessWidget {
  const AboutCarelifyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. دعم اللغة والـ Dark Mode الديناميكي
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final Color cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color appBarColor = isDark ? const Color(0xFF0F172A) : Colors.white;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1B365D);
    final Color subTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: appBarColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isAr ? 'عن Carelify والذكاء الاصطناعي' : 'About Carelify & AI',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Image.asset(
                  'assets/images/splash_character.png',
                  height: 80,
                  errorBuilder: (c, e, s) => const Icon(
                    Icons.spa,
                    size: 60,
                    color: Color(0xFF139A9A),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Carelify App',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                // تم إزالة سطر الـ Version من هنا
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildInfoTile(
            isAr ? 'مهمتنا' : 'Our Mission',
            isAr
                ? 'يوفر Carelify مساحة آمنة وذكية لتتبع الحالة المزاجية اليومية ودعم الصحة النفسية.'
                : 'Carelify provides a safe, intelligent space for daily mood tracking and wellness support.',
            cardColor,
            textColor,
            subTextColor,
            borderColor,
          ),
          _buildInfoTile(
            isAr ? 'دور الذكاء الاصطناعي' : 'Role of AI',
            isAr
                ? 'يساعد ذكاؤنا الاصطناعي عن طريق تلخيص الأنماط العاطفية واقتراح آليات التكيف. وهو لا يغني عن العلاج السريري.'
                : 'Our AI assists by summarizing emotional patterns and suggesting coping mechanisms. It does not replace clinical therapy.',
            cardColor,
            textColor,
            subTextColor,
            borderColor,
          ),
          _buildInfoTile(
            isAr ? 'الشروط والأحكام' : 'Terms & Conditions',
            isAr
                ? 'عرض اتفاقية المستخدم وشروط الخدمة.'
                : 'View user agreement and service conditions.',
            cardColor,
            textColor,
            subTextColor,
            borderColor,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    String title,
    String description,
    Color cardColor,
    Color textColor,
    Color subTextColor,
    Color borderColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              color: subTextColor,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}