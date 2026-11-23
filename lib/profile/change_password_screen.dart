import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  // متغيرات شروط كلمة المرور
  bool _hasMinLength = false;
  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _hasDigit = false;
  bool _hasSpecialChar = false; // 👈 إضافة شرط الرمز الخاص

  void _validatePassword(String value) {
    setState(() {
      _hasMinLength = value.length >= 8;
      _hasUppercase = value.contains(RegExp(r'[A-Z]'));
      _hasLowercase = value.contains(RegExp(r'[a-z]'));
      _hasDigit = value.contains(RegExp(r'[0-9]'));
      _hasSpecialChar = value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')); // 👈 فحص الرمز الخاص
    });
  }

  Future<void> _updatePassword(bool isAr) async {
    if (!_formKey.currentState!.validate()) return;

    if (!_hasMinLength || !_hasUppercase || !_hasLowercase || !_hasDigit || !_hasSpecialChar) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isAr ? 'يرجى استيفاء جميع شروط كلمة المرور' : 'Please meet all password requirements'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 1));
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_password', _newPasswordController.text.trim());

    setState(() => _isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isAr ? 'تم تحديث كلمة المرور بنجاح!' : 'Password updated successfully!'),
        backgroundColor: const Color(0xFF139A9A),
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final Color cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1B365D);
    final Color subTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color borderColor = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isAr ? 'تغيير كلمة المرور' : 'Change Password',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // وصف توضيحي أعلى الصفحة
                Text(
                  isAr ? 'أنشئ كلمة مرور قوية تتوافق مع الشروط التالية:' : 'Create a strong password with the following requirements:',
                  style: TextStyle(fontSize: 14, color: subTextColor),
                ),
                const SizedBox(height: 20),

                // 1. حقل كلمة المرور الحالية
                _buildPasswordField(
                  controller: _currentPasswordController,
                  label: isAr ? 'كلمة المرور الحالية' : 'Current Password',
                  obscureText: _obscureCurrent,
                  onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent),
                  textColor: textColor,
                  subTextColor: subTextColor,
                  cardColor: cardColor,
                  borderColor: borderColor,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return isAr ? 'يرجى إدخال كلمة المرور الحالية' : 'Please enter current password';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // 2. حقل كلمة المرور الجديدة
                _buildPasswordField(
                  controller: _newPasswordController,
                  label: isAr ? 'كلمة المرور الجديدة' : 'New Password',
                  obscureText: _obscureNew,
                  onChanged: (val) => _validatePassword(val),
                  onToggle: () => setState(() => _obscureNew = !_obscureNew),
                  textColor: textColor,
                  subTextColor: subTextColor,
                  cardColor: cardColor,
                  borderColor: borderColor,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return isAr ? 'يرجى إدخال كلمة المرور الجديدة' : 'Please enter new password';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // 3. حقل تأكيد كلمة المرور
                _buildPasswordField(
                  controller: _confirmPasswordController,
                  label: isAr ? 'تأكيد كلمة المرور' : 'Confirm New Password',
                  obscureText: _obscureConfirm,
                  onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  textColor: textColor,
                  subTextColor: subTextColor,
                  cardColor: cardColor,
                  borderColor: borderColor,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return isAr ? 'يرجى تأكيد كلمة المرور' : 'Please confirm your password';
                    }
                    if (value != _newPasswordController.text) {
                      return isAr ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // 4. قائمة الشروط (مباشرة أسفل حقل الـ Confirm)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAr ? 'شروط كلمة المرور:' : 'Password requirements:',
                        style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      _buildConditionRow(isAr ? '8 أحرف على الأقل' : 'At least 8 characters', _hasMinLength),
                      const SizedBox(height: 6),
                      _buildConditionRow(isAr ? 'حرف كبير واحد (A-Z)' : 'At least one uppercase letter (A-Z)', _hasUppercase),
                      const SizedBox(height: 6),
                      _buildConditionRow(isAr ? 'حرف صغير واحد (a-z)' : 'At least one lowercase letter (a-z)', _hasLowercase),
                      const SizedBox(height: 6),
                      _buildConditionRow(isAr ? 'رقم واحد على الأقل (0-9)' : 'At least one number (0-9)', _hasDigit),
                      const SizedBox(height: 6),
                      _buildConditionRow(isAr ? 'رمز خاص واحد على الأقل (!@#\$%^&*)' : 'At least one special character (!@#\$%^&*)', _hasSpecialChar), // 👈 السطر الجديد للرمز الخاص
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // 5. زر التحديث المصغر
                Center(
                  child: SizedBox(
                    width: 220,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF139A9A),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      onPressed: _isLoading ? null : () => _updatePassword(isAr),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              isAr ? 'تحديث كلمة المرور' : 'Update Password',
                              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ودجت السطر الخاص بالشرط
  Widget _buildConditionRow(String text, bool isMet) {
    return Row(
      children: [
        Icon(
          isMet ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: isMet ? const Color(0xFF3B82F6) : const Color(0xFF94A3B8), // أزرق عند التحقق
          size: 18,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: isMet ? const Color(0xFF3B82F6) : const Color(0xFF94A3B8),
            fontWeight: isMet ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  // ودجت الحقول
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggle,
    Function(String)? onChanged,
    required Color textColor,
    required Color subTextColor,
    required Color cardColor,
    required Color borderColor,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: subTextColor),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          onChanged: onChanged,
          style: TextStyle(color: textColor, fontSize: 15),
          validator: validator,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF139A9A), size: 22),
            suffixIcon: IconButton(
              icon: Icon(
                obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: subTextColor,
                size: 20,
              ),
              onPressed: onToggle,
            ),
            filled: true,
            fillColor: cardColor,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF139A9A), width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}