import 'dart:async';
import 'package:flutter/material.dart';
import '../auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // الانتقال لصفحة التسجيل بعد 5 ثوانٍ
    Timer(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC), // خلفية ناعمة مثل التصميم
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const Spacer(flex: 2),

              // 1. صورة اللوجو العلوي داخل دائرة
              Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/logo.png', // ضع مسار صورة اللوجو هنا
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFE8F5F5),
                      child: const Icon(
                        Icons.psychology,
                        size: 70,
                        color: Color(0xFF139A9A),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 2. اسم التطبيق Carelify
              const Text(
                'Carelify',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B365D), // أزرق داكن مثل التصميم
                  letterSpacing: 0.5,
                ),
              ),

              const SizedBox(height: 12),

              // 3. النص الفرعي
              Text(
                isAr
                    ? 'عقلك. رحلتك.\nمدعوم دائماً.'
                    : 'Your mind. Your journey.\nAlways supported.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 16,
                  height: 1.4,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const Spacer(flex: 3),

              // 4. صورة الشخصية بالأسفل داخل دائرة
              Container(
                width: 180,
                height: 180,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/splash_character.png', // ضع مسار صورة الشخصية هنا
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: const Color(0xFFE8F5F5),
                      child: const Icon(
                        Icons.emoji_emotions_outlined,
                        size: 80,
                        color: Color(0xFF139A9A),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}