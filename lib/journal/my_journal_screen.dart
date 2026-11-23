import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../activities/activity_screen.dart';
import '../ai/ai_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import 'journal_entry_screen.dart';

class MyJournalScreen extends StatefulWidget {
  const MyJournalScreen({super.key});

  @override
  State<MyJournalScreen> createState() => _MyJournalScreenState();
}

class _MyJournalScreenState extends State<MyJournalScreen> {
  static const String _storageKey = 'journal_entries_list_v1';

  bool _loading = true;
  final List<dynamic> _todayEntries = [];
  final List<dynamic> _previousEntries = [];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  IconData _moodIcon(dynamic m) {
    final int idx = m is int ? m : 1;
    if (idx == 0) return Icons.sentiment_very_satisfied_rounded;
    if (idx == 2) return Icons.sentiment_neutral_rounded;
    if (idx == 3) return Icons.sentiment_dissatisfied_rounded;
    if (idx == 4) return Icons.sentiment_very_dissatisfied_rounded;
    return Icons.sentiment_satisfied_alt_rounded;
  }

  Color _moodColor(dynamic m) {
    final int idx = m is int ? m : 1;
    if (idx == 0) return const Color(0xFF10B981);
    if (idx == 2) return const Color(0xFFF59E0B);
    if (idx == 3) return const Color(0xFF6366F1);
    if (idx == 4) return const Color(0xFFEF4444);
    return const Color(0xFF0EA5E9);
  }

  Future<void> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    final todayIso = DateTime.now().toIso8601String().split('T').first;

    final all = [];
  
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            all.add(Map<String, dynamic>.from(item));
          }
        }
      }
    }

    final  List<dynamic>todayList = [];
    final  List<dynamic> prevList = [];

    for (final e in all) {
      if (e['dateIso'] == todayIso) {
        todayList.add(e);
      } else {
        prevList.add(e);
      }
    }

    if (!mounted) return;
    setState(() {
      _todayEntries
        ..clear()
        ..addAll(todayList);
      _previousEntries
        ..clear()
        ..addAll(prevList);
      _loading = false;
    });
  }

  String _todayLabel() {
    final now = DateTime.now();
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr
        ? '${now.day}/${now.month}/${now.year}'
        : '${now.month}/${now.day}/${now.year}';
  }

  Future<void> _goToEditor({Map<String, dynamic>? existing}) async {
    final res = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JournalEntryScreen(existingEntry: existing),
      ),
    );
    if (res != null && mounted) {
      await _loadEntries();
    }
  }

  void _openReadOnlyDialog(Map<String, dynamic> entry) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color card = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color fg =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1B2A4A);
    final Color muted =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final mood = entry['moodIndex'];
    final bool isVoice = entry['isVoiceEntry'] == true;
    final String? voicePath = entry['voicePath']?.toString();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(_moodIcon(mood), color: _moodColor(mood)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                entry['title']?.toString() ?? '',
                style: TextStyle(color: fg, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry['dateLabel']?.toString() ?? '',
              style: TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Text(
              entry['content']?.toString() ?? '',
              style: TextStyle(color: fg, fontSize: 14, height: 1.5),
            ),
            if (isVoice && voicePath != null && voicePath.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.mic_rounded,
                    size: 16,
                    color: Color(0xFF0D8A7E),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _tr('Voice recording saved', 'تم حفظ تسجيل صوتي'),
                      style: TextStyle(color: muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              _tr('Close', 'إغلاق'),
              style: const TextStyle(color: Color(0xFF0D8A7E)),
            ),
          ),
        ],
      ),
    );
  }

  void _handleEntryTap(Map<String, dynamic> entry) {
    final bool isDraft = entry['isDraft'] == true;
    if (isDraft) {
      _goToEditor(existing: entry);
    } else {
      _openReadOnlyDialog(entry);
    }
  }

  Widget _buildEntryCard(
    Map<String, dynamic> entry, {
    required Color card,
    required Color border,
    required Color fg,
    required Color muted,
  }) {
    final mood = entry['moodIndex'];
    final color = _moodColor(mood);
    final bool isDraft = entry['isDraft'] == true;

    return InkWell(
      onTap: () => _handleEntryTap(entry),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(_moodIcon(mood), color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry['dateLabel']?.toString() ?? '',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      if (isDraft) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFF59E0B).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _tr('Draft', 'مسودة'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFD97706),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry['title']?.toString() ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: fg,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    entry['content']?.toString() ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                ],
              ),
            ),
            Icon(
              isDraft ? Icons.edit_outlined : Icons.lock_outline_rounded,
              size: 18,
              color: muted,
            ),
          ],
        ),
      ),
    );
  }

  void _handleBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF6F9F9);
    final Color card = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color border =
        isDark ? const Color(0xFF334155) : const Color(0xFFE5ECEC);
    final Color fg =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1B2A4A);
    final Color muted =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color teal = const Color(0xFF0D8A7E);

    if (_loading) {
      return Scaffold(
        backgroundColor: bg,
        body: Center(child: CircularProgressIndicator(color: teal)),
      );
    }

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
            onPressed: () => _handleBack(context),
          ),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 105),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('My Journal', 'يومياتي'),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 18),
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
                        onPressed: () => _goToEditor(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _tr('New entry for today', 'تدوينة جديدة لليوم'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.add_rounded, size: 22),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _tr('Today', 'اليوم'),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _todayLabel(),
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                    const SizedBox(height: 12),
                    if (_todayEntries.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF133A3A)
                                    : const Color(0xFFE7F2F2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  'assets/images/journal_character.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Icon(
                                    Icons.edit_note_rounded,
                                    color: teal,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                _tr(
                                  'Your first entry will appear here.',
                                  'ستظهر أول تدوينة لكِ هنا.',
                                ),
                                style: TextStyle(fontSize: 14, color: muted),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._todayEntries.map(
                        (e) => _buildEntryCard(
                          e,
                          card: card,
                          border: border,
                          fg: fg,
                          muted: muted,
                        ),
                      ),
                    const SizedBox(height: 20),
                    Text(
                      _tr('Previous entries', 'التدوينات السابقة'),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_previousEntries.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: border),
                        ),
                        child: Text(
                          _tr(
                            'No previous entries yet.',
                            'لا توجد تدوينات سابقة حتى الآن.',
                          ),
                          style: TextStyle(fontSize: 14, color: muted),
                        ),
                      )
                    else
                      ..._previousEntries.map(
                        (e) => _buildEntryCard(
                          e,
                          card: card,
                          border: border,
                          fg: fg,
                          muted: muted,
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                right: isAr ? null : 18,
                left: isAr ? 18 : null,
                bottom: 14,
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AiChatScreen()),
                  ),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF133A3A)
                          : const Color(0xFFE6F4F4),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/splash_character.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.auto_awesome_rounded,
                          color: teal,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 2,
          type: BottomNavigationBarType.fixed,
          backgroundColor: card,
          selectedItemColor: teal,
          unselectedItemColor: muted,
          onTap: (int i) {
            if (i == 2) return;
            Widget? next;
            if (i == 0) next = const HomeScreen();
            if (i == 1) next = const ActivityScreen();
            if (i == 3) next = const DashboardScreen();
            if (i == 4) next = const ProfileScreen();
            if (next != null) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => next!),
              );
            }
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home_rounded),
              label: _tr('Home', 'الرئيسية'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.auto_awesome_outlined),
              activeIcon: const Icon(Icons.auto_awesome_rounded),
              label: _tr('Activity', 'الأنشطة'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined),
              activeIcon: const Icon(Icons.menu_book_rounded),
              label: _tr('Journal', 'اليوميات'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined),
              activeIcon: const Icon(Icons.bar_chart_rounded),
              label: _tr('Dashboard', 'اللوحة'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person_rounded),
              label: _tr('Profile', 'حسابي'),
            ),
          ],
        ),
      ),
    );
  }
}