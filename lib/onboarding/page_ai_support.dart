import 'package:flutter/material.dart';

class PageAiSupport extends StatelessWidget {
  const PageAiSupport({super.key});

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Image.asset(
            'assets/images/onboarding_character_4.png', // حطي صورة صفحة دعم الذكاء الاصطناعي هنا
            height: 150,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.lightbulb_outline, size: 90, color: Color(0xFF139A9A)),
          ),
          const SizedBox(height: 16),
          Text(
            isAr ? 'كيف يدعمك Carelify AI' : 'How Carelify AI Supports You',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            isAr
                ? 'يساعدك الذكاء الاصطناعي الخاص بنا على فهم نفسك بشكل أفضل'
                : 'Our AI helps you reflect, understand yourself better, and find helpful resources.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          _buildSectionBox(
            title: isAr ? 'ما يمكن للذكاء الاصطناعي فعله:' : 'What AI can do:',
            items: [
              isAr ? 'تقديم تحليلات واقتراحات مخصصة' : 'Provide personalized insights',
              isAr ? 'اقتراب أنشطة وموارد مفيدة' : 'Suggest activities and resources',
              isAr ? 'مساعدتك في التفكير في أفكارك' : 'Help you reflect on your thoughts',
            ],
            isPositive: true,
          ),
          const SizedBox(height: 12),
          _buildSectionBox(
            title: isAr ? 'ما لا يمكن للذكاء الاصطناعي فعله:' : 'What AI cannot do:',
            items: [
              isAr ? 'تشخيص أي حالة طبية' : 'Diagnose any condition',
              isAr ? 'استبدال الاستشارة الطبية المتخصصة' : 'Replace professional medical advice',
              isAr ? 'وصف أو تغيير الأدوية' : 'Change or prescribe medications',
            ],
            isPositive: false,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionBox({required String title, required List<String> items, required bool isPositive}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPositive ? const Color(0xFFE8F5F5) : const Color(0xFFFDEEED),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isPositive ? const Color(0xFF139A9A) : Colors.red)),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Row(
                children: [
                  Icon(
                    isPositive ? Icons.check_circle : Icons.cancel,
                    size: 16,
                    color: isPositive ? const Color(0xFF139A9A) : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item, style: const TextStyle(fontSize: 12))),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}