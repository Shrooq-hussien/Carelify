import 'package:flutter/material.dart';

class PageDisclaimer extends StatelessWidget {
  const PageDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/onboarding_character_2.png', // حطي صورة صفحة التنبيه الهام هنا
            height: 160,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.security, size: 100, color: Color(0xFF139A9A)),
          ),
          const SizedBox(height: 30),
          Text(
            isAr ? 'تنبيه هام' : 'Important Disclaimer',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            isAr
                ? 'تطبيق Carelify هو تطبيق للمساعدة الذاتية والدعم النفسي. ليس جهازاً طبياً ولا يقدم تشخيصاً طبياً.'
                : 'Carelify is a self-help and mental wellbeing support app. It is not a medical device.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 30),
          _buildInfoItem(isAr ? 'ليس أداة تشخيص طبية' : 'Not a diagnostic tool', Icons.favorite_border),
          const SizedBox(height: 12),
          _buildInfoItem(isAr ? 'ليس بديلاً عن الطبيب أو المعالج' : 'Not a replacement for a doctor or therapist', Icons.person_outline),
          const SizedBox(height: 12),
          _buildInfoItem(isAr ? 'للدعم التعليمي والإدارة الذاتية فقط' : 'For educational and self-management support only', Icons.info_outline),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF139A9A)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}