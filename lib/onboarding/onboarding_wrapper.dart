import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'page_language.dart';
import 'page_disclaimer.dart';
import 'page_consent.dart';
import 'page_ai_support.dart';
import '../home/home_screen.dart';

class OnboardingWrapper extends StatefulWidget {
  const OnboardingWrapper({super.key});

  @override
  State<OnboardingWrapper> createState() => _OnboardingWrapperState();
}

class _OnboardingWrapperState extends State<OnboardingWrapper> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  void _finishOnboarding() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: isAr ? Alignment.centerLeft : Alignment.centerRight,
              child: TextButton(
                onPressed: _finishOnboarding,
                child: Text(isAr ? 'تخطي' : 'Skip', style: const TextStyle(color: Colors.grey)),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                children: const [
                  PageLanguage(),
                  PageDisclaimer(),
                  PageConsent(),
                  PageAiSupport(),
                ],
              ),
            ),
            _buildNavigationFooter(isAr),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationFooter(bool isAr) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: _currentIndex == 3
          ? SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF139A9A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                ),
                onPressed: _finishOnboarding,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(isAr ? 'ابدأ الآن' : 'Get Started', style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Icon(isAr ? Icons.arrow_back : Icons.arrow_forward, color: Colors.white),
                  ],
                ),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(
                    4,
                    (index) => Container(
                      margin: const EdgeInsets.all(4),
                      width: _currentIndex == index ? 12 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentIndex == index ? const Color(0xFF139A9A) : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                FloatingActionButton(
                  mini: true,
                  backgroundColor: const Color(0xFF139A9A),
                  elevation: 0,
                  onPressed: () {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                  child: Icon(isAr ? Icons.arrow_back : Icons.arrow_forward, color: Colors.white),
                ),
              ],
            ),
    );
  }
}