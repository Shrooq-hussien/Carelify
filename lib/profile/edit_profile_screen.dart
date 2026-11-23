import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstNameController.text = prefs.getString('first_name') ?? 'DD';
      _lastNameController.text = prefs.getString('last_name') ?? 'Ahmed';
      _emailController.text = prefs.getString('email') ?? 'DD@H.EG';
      _phoneController.text = prefs.getString('phone_number') ?? '+20 123 456 7890';
    });
  }

  Future<void> _saveProfileData(bool isAr) async {
    // 1. التحقق من صحة المدخلات عبر الـ Form Validation
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('first_name', _firstNameController.text.trim());
    await prefs.setString('last_name', _lastNameController.text.trim());
    await prefs.setString('email', _emailController.text.trim());
    await prefs.setString('phone_number', _phoneController.text.trim());

    // تحديث user_name للربط مع باقي الشاشات
    await prefs.setString('user_name', _firstNameController.text.trim());

    setState(() => _isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAr ? 'تم حفظ التغييرات بنجاح!' : 'Changes saved successfully!',
        ),
        backgroundColor: const Color(0xFF139A9A),
      ),
    );
    Navigator.pop(context, true); // العودة مع إشارة للتحديث
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. فحص اللغة الحالية لتطبيق الترجمة
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';

    // 2. فحص وضع الـ Dark Mode لتطبيق الألوان
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1B365D);
    final Color subTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color fieldFillColor = isDark ? const Color(0xFF1E293B) : Colors.white;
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
          isAr ? 'تعديل الملف الشخصي' : 'Edit Profile',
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
              children: [
                const SizedBox(height: 10),

                // صورة الملف الشخصي + أيقونة الكاميرا
                Center(
                  child: Stack(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF133A3A) : const Color(0xFFE2F1F1),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF139A9A), width: 2),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 55,
                          color: Color(0xFF139A9A),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF139A9A),
                            shape: BoxShape.circle,
                            border: Border.all(color: backgroundColor, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // First Name Validation
                _buildFormField(
                  controller: _firstNameController,
                  label: isAr ? 'الاسم الأول' : 'First Name',
                  icon: Icons.person_outline,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  fillColor: fieldFillColor,
                  borderColor: borderColor,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return isAr ? 'يرجى إدخال الاسم الأول' : 'Please enter your first name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // Last Name Validation
                _buildFormField(
                  controller: _lastNameController,
                  label: isAr ? 'اسم العائلة' : 'Last Name',
                  icon: Icons.person_outline,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  fillColor: fieldFillColor,
                  borderColor: borderColor,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return isAr ? 'يرجى إدخال اسم العائلة' : 'Please enter your last name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // Email Validation
                _buildFormField(
                  controller: _emailController,
                  label: isAr ? 'البريد الإلكتروني' : 'Email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  fillColor: fieldFillColor,
                  borderColor: borderColor,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return isAr ? 'يرجى إدخال البريد الإلكتروني' : 'Please enter your email';
                    }
                    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex.hasMatch(value.trim())) {
                      return isAr ? 'يرجى إدخال بريد إلكتروني صحيح' : 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // Phone Validation
                _buildFormField(
                  controller: _phoneController,
                  label: isAr ? 'رقم الهاتف' : 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  fillColor: fieldFillColor,
                  borderColor: borderColor,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return isAr ? 'يرجى إدخال رقم الهاتف' : 'Please enter your phone number';
                    }
                    if (value.trim().length < 8) {
                      return isAr ? 'يرجى إدخال رقم هاتف صحيح' : 'Please enter a valid phone number';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 36),

                // Save Button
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
                    onPressed: _isLoading ? null : () => _saveProfileData(isAr),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            isAr ? 'حفظ التغييرات' : 'Save Changes',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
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

  // TextFormField مخصص يدعم الألوان والـ Validation والترجمة
  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    required Color textColor,
    required Color subTextColor,
    required Color fillColor,
    required Color borderColor,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: subTextColor,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(color: textColor, fontSize: 15),
          validator: validator,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF139A9A), size: 22),
            filled: true,
            fillColor: fillColor,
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