import 'package:flutter/material.dart';
import '../home/home_screen.dart';

class InitialAssessmentScreen extends StatelessWidget {
  final VoidCallback onStart;

  const InitialAssessmentScreen({super.key, required this.onStart});

  void _goToHome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 160,
            height: 160,
            decoration: const BoxDecoration(
              color: Color(0xFFE2F1F1),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/splash_character.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.psychology,
                  size: 90,
                  color: Color(0xFF139A9A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            isAr ? 'التقييم الأولي' : 'Initial Assessment',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B365D),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isAr
                ? 'دعنا نفهم كيف تشعر حتى نتمكن من تخصيص تجربتك واقتراح أكثر الأنشطة فائدة لك.'
                : 'Let\'s understand how you\'re feeling so we can personalize your experience and suggest the most helpful activities for you.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF7F7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _buildInfoRow(
                  Icons.timer_outlined,
                  isAr ? 'يستغرق دقائق معدودة' : 'Takes a few minutes',
                ),
                const SizedBox(height: 10),
                _buildInfoRow(
                  Icons.lock_outline,
                  isAr ? 'إجاباتك خاصة وآمنة بالكامل' : 'Your answers are private',
                ),
                const SizedBox(height: 10),
                _buildInfoRow(
                  Icons.favorite_border,
                  isAr
                      ? 'يساعدنا على تقديم دعم أفضل لك'
                      : 'Helps us support you better',
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF139A9A),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              onPressed: onStart,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isAr ? 'ابدأ التقييم' : 'Start Assessment',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isAr ? Icons.arrow_back : Icons.arrow_forward,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => _goToHome(context),
            child: Text(
              isAr ? 'التخطي للرئيسية' : 'Skip to Home',
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF139A9A)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF1E293B),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}