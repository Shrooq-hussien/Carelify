import 'package:flutter/material.dart';

class PageConsent extends StatefulWidget {
  const PageConsent({super.key});

  @override
  State<PageConsent> createState() => _PageConsentState();
}

class _PageConsentState extends State<PageConsent> {
  bool _dataStorage = true;
  bool _useAI = true;
  bool _clinicianConnection = true;

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/onboarding_character_3.png', // حطي صورة صفحة الموافقة هنا
            height: 150,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.assignment_turned_in_outlined, size: 90, color: Color(0xFF139A9A)),
          ),
          const SizedBox(height: 20),
          Text(
            isAr ? 'موافقات الاستخدام' : 'Your Consent',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            isAr
                ? 'لتقديم أفضل تجربة، نحتاج لموافقتك على الأمور التالية:'
                : 'To provide you with the best experience, we need your consent for the following:',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 20),
          _buildSwitchTile(
            title: isAr ? 'تخزين البيانات' : 'Data Storage',
            subtitle: isAr ? 'أوافق على تخزين بياناتي بشكل آمن' : 'I agree to store my data securely to provide support.',
            value: _dataStorage,
            onChanged: (val) => setState(() => _dataStorage = val),
          ),
          _buildSwitchTile(
            title: isAr ? 'استخدام الذكاء الاصطناعي' : 'Use of AI',
            subtitle: isAr ? 'أوافق على استخدام ميزات الذكاء الاصطناعي' : 'I agree to use AI features to receive personalized insights.',
            value: _useAI,
            onChanged: (val) => setState(() => _useAI = val),
          ),
          _buildSwitchTile(
            title: isAr ? 'الربط مع الطبيب (اختياري)' : 'Clinician Connection (Optional)',
            subtitle: isAr ? 'أوافق على مشاركة البيانات مع الطبيب مستقبلاً' : 'I agree to the option of sharing data with a clinician.',
            value: _clinicianConnection,
            onChanged: (val) => setState(() => _clinicianConnection = val),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({required String title, required String subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: SwitchListTile(
        activeThumbColor: const Color(0xFF139A9A),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}