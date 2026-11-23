import 'package:flutter/material.dart';
import '../main.dart';

class PageLanguage extends StatelessWidget {
  const PageLanguage({super.key});

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/onboarding_character_1.png', // حطي صورة صفحة اللغة هنا
            height: 160,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.language, size: 100, color: Color(0xFF139A9A)),
          ),
          const SizedBox(height: 30),
          Text(
            isAr ? 'اختر لغتك' : 'Choose your language',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            isAr ? 'يمكنك تغيير هذا لاحقاً من الإعدادات' : 'You can change this later in Settings.',
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 30),
          _buildLanguageOption(
            context,
            title: 'English',
            isSelected: !isAr,
            onTap: () {
  localeNotifier.value = const Locale('en');
},
          ),
          const SizedBox(height: 12),
          _buildLanguageOption(
            context,
            title: 'العربية',
            isSelected: isAr,
            onTap: () {
  localeNotifier.value = const Locale('ar');
},
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, {required String title, required bool isSelected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F5F5) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFF139A9A) : Colors.grey.shade300, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.language, color: Colors.grey),
            const SizedBox(width: 16),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const Spacer(),
            if (isSelected) const Icon(Icons.check_circle, color: Color(0xFF139A9A)),
          ],
        ),
      ),
    );
  }
}