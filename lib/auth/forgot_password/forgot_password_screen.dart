import 'package:flutter/material.dart';
import 'verify_code_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isEmailValid = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateEmail);
  }

  void _validateEmail() {
    final text = _emailController.text.trim();
    // التحقق من أن الإيميل ليس فارغاً ويتبع صيغة البريد الإلكتروني
    final isNotEmpty = text.isNotEmpty;
    final isEmailFormat = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(text);

    setState(() {
      _isEmailValid = isNotEmpty && isEmailFormat;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // الأيقونة العلوية داخل دائرة ناعمة
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2F1F1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.email_outlined,
                  size: 50,
                  color: Color(0xFF139A9A),
                ),
              ),

              const SizedBox(height: 24),

              // العنوان والوصف
              Text(
                isAr ? 'هل نسيت كلمة المرور؟' : 'Forgot your password?',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isAr
                    ? 'أدخل البريد الإلكتروني المرتبط بحسابك وسنرسل لك رمز التحقق.'
                    : 'Enter the email associated with your account and we\'ll send you a code.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 32),

              // حقل البريد الإلكتروني
              Align(
                alignment: isAr ? Alignment.centerRight : Alignment.centerLeft,
                child: Text(
                  isAr ? 'البريد الإلكتروني' : 'Email',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF334155),
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'sara@example.com',
                  prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF64748B)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(color: Color(0xFF139A9A), width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // زر Send Code (يتفعل فقط عند كتابة إيميل صحيح)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isEmailValid ? const Color(0xFF3B9B9B) : const Color(0xFFB0D8D8),
                    disabledBackgroundColor: const Color(0xFFB0D8D8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: _isEmailValid
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VerifyCodeScreen(
                                email: _emailController.text.trim(),
                              ),
                            ),
                          );
                        }
                      : null, // يلغي التفاعل في حالة عدم الصحة
                  child: Text(
                    isAr ? 'إرسال الرمز' : 'Send Code',
                    style: TextStyle(
                      fontSize: 16,
                      color: _isEmailValid ? Colors.white : Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}