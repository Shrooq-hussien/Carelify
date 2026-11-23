import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _hasMinLength = false;
  bool _hasNumber = false;
  bool _hasLetter = false;
  bool _hasSpecialChar = false;
  bool _passwordsMatch = false;

  void _validatePassword(String value) {
    setState(() {
      _hasMinLength = value.length >= 8;
      _hasNumber = value.contains(RegExp(r'[0-9]'));
      _hasLetter = value.contains(RegExp(r'[a-zA-Z]'));
      _hasSpecialChar = value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
      _passwordsMatch = value.isNotEmpty && value == _confirmPasswordController.text;
    });
  }

  void _validateConfirmPassword(String value) {
    setState(() {
      _passwordsMatch = value.isNotEmpty && value == _passwordController.text;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(elevation: 0, backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.black)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAr ? 'إنشاء حساب جديد' : 'Create your account',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                isAr ? 'انضم إلى Carelify وابدأ رحلتك' : 'Join Carelify and start your journey.',
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: isAr ? 'الاسم الأول' : 'First name',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        labelText: isAr ? 'اسم العائلة' : 'Last name',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email_outlined),
                  labelText: isAr ? 'البريد الإلكتروني' : 'Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.phone_outlined),
                  labelText: isAr ? 'رقم الهاتف' : 'Phone number',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                onChanged: _validatePassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  labelText: isAr ? 'كلمة المرور' : 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                onChanged: _validateConfirmPassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  labelText: isAr ? 'تأكيد كلمة المرور' : 'Confirm password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              _buildValidationCheck(isAr ? '8 أحرف على الأقل' : 'At least 8 characters', _hasMinLength),
              _buildValidationCheck(isAr ? 'يتضمن رقماً' : 'Include a number', _hasNumber),
              _buildValidationCheck(isAr ? 'يتضمن حرفاً' : 'Include a letter', _hasLetter),
              _buildValidationCheck(isAr ? 'يتضمن رمزاً خاصاً' : 'Include a special character', _hasSpecialChar),
              _buildValidationCheck(isAr ? 'كلمتا المرور متطابقتان' : 'Passwords match', _passwordsMatch),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF139A9A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(isAr ? 'إنشاء حساب' : 'Create Account', style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildValidationCheck(String text, bool isMatched) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(
            isMatched ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: isMatched ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: isMatched ? Colors.black : Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}