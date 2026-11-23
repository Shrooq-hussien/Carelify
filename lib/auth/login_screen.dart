import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'signup_screen.dart';
import 'forgot_password/forgot_password_screen.dart';
import '../onboarding/onboarding_wrapper.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _obscureText = true;
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
  }

  void _validateForm() {
    final emailText = _emailController.text.trim();
    final passwordText = _passwordController.text.trim();

    // التحقق من صحة صيغة الإيميل
    final isEmailValid = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(emailText);
    final isPasswordNotEmpty = passwordText.length >= 8;

    setState(() {
      _isFormValid = isEmailValid && isPasswordNotEmpty;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
  if (!_isFormValid) return;

  SharedPreferences prefs = await SharedPreferences.getInstance();
  
  // 🔹 حفظ الإيميل/الاسم المُدخل ليقرأه التطبيق في الصفحة الرئيسية
  await prefs.setString('user_name', _emailController.text.trim());

  bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

  if (!mounted) return;

  if (!hasSeenOnboarding) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingWrapper()),
    );
  } else {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),

              // 1. صورة الشخصية
              Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2F1F1),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(15),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/login_character.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.emoji_emotions_outlined,
                      size: 80,
                      color: Color(0xFF139A9A),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 2. العنوان
              Text(
                isAr ? 'مرحباً بعودتك' : 'Welcome back',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isAr ? 'سجل الدخول لمتابعة رحلتك' : 'Sign in to continue your journey.',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 28),

              // 3. حقل البريد الإلكتروني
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
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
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

              const SizedBox(height: 18),

              // 4. حقل كلمة المرور
              Align(
                alignment: isAr ? Alignment.centerRight : Alignment.centerLeft,
                child: Text(
                  isAr ? 'كلمة المرور' : 'Password',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF334155),
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscureText,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF64748B)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: const Color(0xFF64748B),
                    ),
                    onPressed: () => setState(() => _obscureText = !_obscureText),
                  ),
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

              // 5. زر نسيت كلمة المرور
              Align(
                alignment: isAr ? Alignment.centerLeft : Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: HoverTextLink(
                    text: isAr ? 'نسيت كلمة المرور؟' : 'Forgot password?',
                    style: const TextStyle(
                      color: Color(0xFF139A9A),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 6. زر تسجيل الدخول
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isFormValid ? const Color(0xFF3B9B9B) : const Color(0xFFB0D8D8),
                    disabledBackgroundColor: const Color(0xFFB0D8D8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: _isFormValid ? _handleLogin : null,
                  child: Text(
                    isAr ? 'تسجيل الدخول' : 'Sign in',
                    style: TextStyle(
                      fontSize: 16,
                      color: _isFormValid ? Colors.white : Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 7. Google / Apple
              Text(
                isAr ? 'أو المتابعة باستخدام' : 'or continue with',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          backgroundColor: Colors.white,
                        ),
                        onPressed: () {},
                        icon: Image.network(
                          'https://upload.wikimedia.org/wikipedia/commons/5/53/Google_%22G%22_Logo.svg',
                          height: 22,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata, color: Colors.red, size: 26),
                        ),
                        label: const Text(
                          'Google',
                          style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          backgroundColor: Colors.white,
                        ),
                        onPressed: () {},
                        icon: const Icon(Icons.apple, size: 26, color: Colors.black),
                        label: const Text(
                          'Apple',
                          style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // 8. إنشاء حساب
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isAr ? 'ليس لديك حساب؟ ' : "Don't have an account? ",
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
                  ),
                  HoverTextLink(
                    text: isAr ? 'إنشاء حساب' : 'Create account',
                    style: const TextStyle(
                      color: Color(0xFF139A9A),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SignUpScreen()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class HoverTextLink extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final TextStyle style;

  const HoverTextLink({
    super.key,
    required this.text,
    required this.onTap,
    required this.style,
  });

  @override
  State<HoverTextLink> createState() => _HoverTextLinkState();
}

class _HoverTextLinkState extends State<HoverTextLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isHovered = true),
        onTapUp: (_) => setState(() => _isHovered = false),
        onTapCancel: () => setState(() => _isHovered = false),
        onTap: widget.onTap,
        child: Text(
          widget.text,
          style: widget.style.copyWith(
            decoration: _isHovered ? TextDecoration.underline : TextDecoration.none,
            decorationColor: widget.style.color ?? const Color(0xFF139A9A),
          ),
        ),
      ),
    );
  }
} 