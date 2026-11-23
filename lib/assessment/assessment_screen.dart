import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'initial_assessment_screen.dart';
import 'assessment_questions_screen.dart';
import '../home/home_screen.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  bool _hasStarted = false;

  void _goToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  Future<void> _handleQuizComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('assessment_quiz_completed_v1', true);
    await prefs.setBool('quiz_completed', true);

    if (!mounted) return;
    if (Navigator.canPop(context)) {
      Navigator.pop(context, true);
    } else {
      _goToHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            isAr ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
            color: const Color(0xFF1E293B),
            size: 20,
          ),
          onPressed: () {
            if (_hasStarted) {
              setState(() => _hasStarted = false);
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context, false);
            } else {
              _goToHome();
            }
          },
        ),
      ),
      body: SafeArea(
        child: _hasStarted
            ? AssessmentQuestionsScreen(
                onBackToStart: () => setState(() => _hasStarted = false),
                onComplete: _handleQuizComplete,
              )
            : InitialAssessmentScreen(
                onStart: () => setState(() => _hasStarted = true),
              ),
      ),
    );
  }
}