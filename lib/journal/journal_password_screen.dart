import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/secure_vault.dart';

import 'my_journal_screen.dart';

class JournalPasswordScreen extends StatefulWidget {
  final bool isSetupMode;

  const JournalPasswordScreen({
    super.key,
    required this.isSetupMode,
  });

  @override
  State<JournalPasswordScreen> createState() => _JournalPasswordScreenState();
}

class _JournalPasswordScreenState extends State<JournalPasswordScreen> {
  static const String _kJournalPrivacyDoneKey = 'journal_privacy_setup_done_v1';
  static const String _kJournalHasPasswordKey = 'journal_has_password_v1';

  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();

  String? _errorText;
  bool _submitting = false;
  bool _obscure = true;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  Future<void> _openJournal() async {
    if (!mounted) return;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MyJournalScreen()),
    );
  }

  Future<void> _handleSubmit() async {
    if (_submitting) return;
    final pass = _passCtrl.text.trim();
    final prefs = await SharedPreferences.getInstance();

    if (widget.isSetupMode) {
      final confirm = _confirmCtrl.text.trim();
      if (pass.length < 4) {
        setState(() {
          _errorText = _tr(
            'Password must be at least 4 characters.',
            'كلمة المرور يجب ألا تقل عن 4 أحرف أو أرقام.',
          );
        });
        return;
      }
      if (pass != confirm) {
        setState(() {
          _errorText = _tr(
            'Passwords do not match.',
            'كلمتا المرور غير متطابقتين.',
          );
        });
        return;
      }

      setState(() {
        _submitting = true;
        _errorText = null;
      });

      // Stored as a salted hash in the platform keystore (never plain text).
      await SecureVault.instance.setPassword(pass);
      await prefs.setBool(_kJournalHasPasswordKey, true);
      await prefs.setBool(_kJournalPrivacyDoneKey, true);

      await _openJournal();
    } else {
      // Older builds stored the password in plain text: convert it first.
      await SecureVault.instance.migrateLegacyPassword();
      if (!await SecureVault.instance.hasPassword()) {
        await prefs.setBool(_kJournalHasPasswordKey, false);
        await _openJournal();
        return;
      }

      if (!await SecureVault.instance.verifyPassword(pass)) {
        setState(() {
          _errorText = _tr(
            'Incorrect password. Try again.',
            'كلمة المرور غير صحيحة، حاولي مرة أخرى.',
          );
        });
        return;
      }

      setState(() {
        _submitting = true;
        _errorText = null;
      });

      await _openJournal();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF6F9F9);
    final Color card = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color fg =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1B2A4A);
    final Color muted =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color teal = const Color(0xFF0D8A7E);

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              isAr ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
              color: fg,
            ),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text(
                  widget.isSetupMode
                      ? _tr('Set Journal Password', 'تعيين كلمة مرور اليوميات')
                      : _tr('Unlock Journal', 'فتح اليوميات'),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.isSetupMode
                      ? _tr(
                          'Create a password to protect your journal entries.',
                          'أنشئي كلمة مرور لحماية تدويناتكِ الشخصية.',
                        )
                      : _tr(
                          'Enter your journal password to continue.',
                          'أدخلي كلمة مرور اليوميات للمتابعة.',
                        ),
                  style: TextStyle(fontSize: 14, color: muted),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  style: TextStyle(color: fg),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: card,
                    hintText: _tr('Password', 'كلمة المرور'),
                    hintStyle: TextStyle(color: muted),
                    prefixIcon: Icon(Icons.lock_outline_rounded, color: teal),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: muted,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                if (widget.isSetupMode) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: _confirmCtrl,
                    obscureText: _obscure,
                    style: TextStyle(color: fg),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: card,
                      hintText: _tr(
                        'Confirm Password',
                        'تأكيد كلمة المرور',
                      ),
                      hintStyle: TextStyle(color: muted),
                      prefixIcon: Icon(Icons.lock_outline_rounded, color: teal),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
                if (_errorText != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorText!,
                    style: const TextStyle(
                      color: Color(0xFFEF4444),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    onPressed: _submitting ? null : _handleSubmit,
                    child: Text(
                      widget.isSetupMode
                          ? _tr('Save Password', 'حفظ كلمة المرور')
                          : _tr('Unlock', 'فتح'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}