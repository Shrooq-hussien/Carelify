import 'dart:async';
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JournalEntryScreen extends StatefulWidget {
  final Map<String, dynamic>? existingEntry;

  const JournalEntryScreen({super.key, this.existingEntry});

  @override
  State<JournalEntryScreen> createState() => _JournalEntryScreenState();
}

class _JournalEntryScreenState extends State<JournalEntryScreen> {
  static const int _maxChars = 1000;
  static const String _storageKey = 'journal_entries_list_v1';

  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  late int _mood;
  bool _voiceMode = false;
  bool _recording = false;
  bool _playing = false;
  int _seconds = 0;
  Timer? _timer;
  String? _voicePath;
  String? _voiceText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(
      text: widget.existingEntry?['title']?.toString() ?? '',
    );
    _bodyCtrl = TextEditingController(
      text: widget.existingEntry?['content']?.toString() ?? '',
    );
    _mood = widget.existingEntry?['moodIndex'] is int
        ? widget.existingEntry!['moodIndex'] as int
        : 1;

    _voicePath = widget.existingEntry?['voicePath']?.toString();
    if (widget.existingEntry?['isVoiceEntry'] == true ||
        (_voicePath != null && _voicePath!.isNotEmpty)) {
      _voiceMode = true;
      _voiceText = widget.existingEntry?['content']?.toString();
    }

    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() => _playing = false);
      }
    });

    _bodyCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    _player.dispose();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  String _tr(String en, String ar) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    return isAr ? ar : en;
  }

  String _moodText(int i) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (i == 0) return isAr ? 'رائع' : 'Great';
    if (i == 2) return isAr ? 'عادي' : 'Okay';
    if (i == 3) return isAr ? 'منخفض' : 'Low';
    if (i == 4) return isAr ? 'ثقيل' : 'Heavy';
    return isAr ? 'جيد' : 'Good';
  }

  IconData _moodIcon(int i) {
    if (i == 0) return Icons.sentiment_very_satisfied_rounded;
    if (i == 2) return Icons.sentiment_neutral_rounded;
    if (i == 3) return Icons.sentiment_dissatisfied_rounded;
    if (i == 4) return Icons.sentiment_very_dissatisfied_rounded;
    return Icons.sentiment_satisfied_alt_rounded;
  }

  Color _moodColor(int i) {
    if (i == 0) return const Color(0xFF10B981);
    if (i == 2) return const Color(0xFFF59E0B);
    if (i == 3) return const Color(0xFF6366F1);
    if (i == 4) return const Color(0xFFEF4444);
    return const Color(0xFF0EA5E9);
  }

  String _clock(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  Future<void> _toggleRecord() async {
    if (_recording) {
      _timer?.cancel();
      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        _recording = false;
        if (path != null && path.isNotEmpty) {
          _voicePath = path;
        }
        _voiceText = _tr(
          'Voice note (${_clock(_seconds)})',
          'تسجيل صوتي (${_clock(_seconds)})',
        );
      });
    } else {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _tr(
                'Microphone permission is required to record.',
                'يلزم السماح باستخدام الميكروفون للتسجيل.',
              ),
            ),
          ),
        );
        return;
      }

      if (_playing) {
        await _player.stop();
        _playing = false;
      }

      String recordPath = '';
      if (!kIsWeb) {
        final dir = await getTemporaryDirectory();
        recordPath =
            '${dir.path}/journal_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      }

      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: recordPath,
      );

      if (!mounted) return;
      setState(() {
        _recording = true;
        _seconds = 0;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    }
  }

  Future<void> _togglePlayback() async {
    if (_voicePath == null || _voicePath!.isEmpty) return;
    if (_playing) {
      await _player.stop();
      if (mounted) setState(() => _playing = false);
    } else {
      await _player.play(
        kIsWeb ? UrlSource(_voicePath!) : DeviceFileSource(_voicePath!),
      );
      if (mounted) setState(() => _playing = true);
    }
  }

  bool get _canSave {
    final bool hasTitle = _titleCtrl.text.trim().isNotEmpty;
    final bool hasText = _bodyCtrl.text.trim().isNotEmpty;
    final bool hasVoice =
        (_voicePath != null && _voicePath!.isNotEmpty) ||
            (_voiceText != null && _voiceText!.isNotEmpty);
    return (hasTitle || hasText || hasVoice) && !_saving && !_recording;
  }

  Future<void> _save({required bool isDraft}) async {
    if (!_canSave) return;
    setState(() => _saving = true);

    if (_playing) {
      await _player.stop();
    }

    final now = DateTime.now();
    final todayIso = now.toIso8601String().split('T').first;
    final shortDate = '${now.day}/${now.month}';
    final rawTitle = _titleCtrl.text.trim();
    final rawBody = _bodyCtrl.text.trim();

    final content = rawBody.isNotEmpty
        ? rawBody
        : (_voiceText ??
            _tr('Voice recording attached', 'مرفق تسجيل صوتي'));

    final title = rawTitle.isNotEmpty
        ? rawTitle
        : (_voiceMode && rawBody.isEmpty
            ? _tr('Voice journal entry', 'تدوينة صوتية')
            : _tr("Today's entry", 'تدوينة اليوم'));

    final entry = <String, dynamic>{
      'id': widget.existingEntry?['id'] ?? now.millisecondsSinceEpoch.toString(),
      'dateIso': widget.existingEntry?['dateIso'] ?? todayIso,
      'dateLabel': widget.existingEntry?['dateLabel'] ?? shortDate,
      'title': title,
      'content': content,
      'moodIndex': _mood,
      'isVoiceEntry':
          _voiceMode || (_voicePath != null && _voicePath!.isNotEmpty),
      'voicePath': _voicePath,
      'isDraft': isDraft,
    };

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    final items = [];

    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final e in decoded) {
          if (e is Map) {
            items.add(Map<String, dynamic>.from(e));
          }
        }
      }
    }

    items.removeWhere((e) => e['id'] == entry['id']);
    items.insert(0, entry);
    await prefs.setString(_storageKey, jsonEncode(items));

    if (!mounted) return;
    Navigator.pop(context, entry);
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF6F9F9);
    final Color fg =
        isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1B2A4A);
    final Color muted =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final Color teal = const Color(0xFF0D8A7E);
    final now = DateTime.now();

    final bool hasSavedAudio =
        !_recording && _voicePath != null && _voicePath!.isNotEmpty;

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
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: Text(
            '${now.day}/${now.month}/${now.year}',
            style: TextStyle(fontSize: 15, color: muted),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _titleCtrl,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: fg,
                        ),
                        decoration: InputDecoration(
                          hintText: _tr('Give it a title', 'اكتبي عنواناً'),
                          hintStyle: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: muted,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _tr('How are you feeling?', 'كيف تشعرين الآن؟'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [0, 1, 2, 3, 4].map((i) {
                          final active = _mood == i;
                          final c = _moodColor(i);
                          return GestureDetector(
                            onTap: () => setState(() => _mood = i),
                            child: Column(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? c.withValues(alpha: 0.16)
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: active
                                        ? Border.all(color: c, width: 2)
                                        : null,
                                  ),
                                  child: Icon(
                                    _moodIcon(i),
                                    size: 30,
                                    color: c,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _moodText(i),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: active
                                        ? FontWeight.bold
                                        : FontWeight.w400,
                                    color: active ? c : muted,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: !_voiceMode
                                      ? teal
                                      : (isDark
                                          ? const Color(0xFF1E293B)
                                          : const Color(0xFFEFF3F4)),
                                  foregroundColor:
                                      !_voiceMode ? Colors.white : fg,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(23),
                                  ),
                                ),
                                onPressed: () async {
                                  if (_recording) {
                                    _timer?.cancel();
                                    await _recorder.stop();
                                    _recording = false;
                                  }
                                  setState(() => _voiceMode = false);
                                },
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: Text(_tr('Write', 'كتابة')),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _voiceMode
                                      ? teal
                                      : (isDark
                                          ? const Color(0xFF1E293B)
                                          : const Color(0xFFEFF3F4)),
                                  foregroundColor:
                                      _voiceMode ? Colors.white : fg,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(23),
                                  ),
                                ),
                                onPressed: () =>
                                    setState(() => _voiceMode = true),
                                icon: const Icon(
                                  Icons.mic_none_rounded,
                                  size: 18,
                                ),
                                label: Text(_tr('Voice', 'تسجيل صوتي')),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (!_voiceMode) ...[
                        TextField(
                          controller: _bodyCtrl,
                          maxLines: 6,
                          maxLength: _maxChars,
                          buildCounter: (_, {
                            required currentLength,
                            required isFocused,
                            maxLength,
                          }) =>
                              const SizedBox.shrink(),
                          style: TextStyle(fontSize: 15, height: 1.5, color: fg),
                          decoration: InputDecoration(
                            hintText: _tr(
                              'Write whatever is on your mind...',
                              'اكتبي كل ما يدور في بالك...',
                            ),
                            hintStyle: TextStyle(color: muted),
                            border: InputBorder.none,
                          ),
                        ),
                        Align(
                          alignment: isAr
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: Text(
                            '${_bodyCtrl.text.length}/$_maxChars',
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E293B)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: _toggleRecord,
                                child: Container(
                                  width: 66,
                                  height: 66,
                                  decoration: BoxDecoration(
                                    color: _recording
                                        ? const Color(0xFFEF4444)
                                        : teal,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _recording
                                        ? Icons.stop_rounded
                                        : Icons.mic_rounded,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _recording
                                    ? _clock(_seconds)
                                    : (_voiceText ??
                                        _tr(
                                          'Tap the mic to record',
                                          'اضغطي على الميكروفون للتسجيل',
                                        )),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: fg,
                                ),
                              ),
                              if (hasSavedAudio) ...[
                                const SizedBox(height: 10),
                                TextButton.icon(
                                  onPressed: _togglePlayback,
                                  icon: Icon(
                                    _playing
                                        ? Icons.stop_circle_outlined
                                        : Icons.play_circle_outline_rounded,
                                    color: teal,
                                  ),
                                  label: Text(
                                    _playing
                                        ? _tr('Stop Audio', 'إيقاف التشغيل')
                                        : _tr('Play Recording', 'تشغيل التسجيل'),
                                    style: TextStyle(color: teal),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              TextField(
                                controller: _bodyCtrl,
                                maxLines: 3,
                                maxLength: _maxChars,
                                buildCounter: (_, {
                                  required currentLength,
                                  required isFocused,
                                  maxLength,
                                }) =>
                                    const SizedBox.shrink(),
                                style: TextStyle(color: fg),
                                decoration: InputDecoration(
                                  hintText: _tr(
                                    'Add a note (optional)...',
                                    'أضيفي ملاحظة (اختياري)...',
                                  ),
                                  hintStyle: TextStyle(color: muted),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: teal,
                            side: BorderSide(
                              color: _canSave
                                  ? teal
                                  : teal.withValues(alpha: 0.35),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          onPressed:
                              _canSave ? () => _save(isDraft: true) : null,
                          child: Text(
                            _tr('Save Draft', 'حفظ مسودة'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _canSave
                                ? teal
                                : (isDark
                                    ? const Color(0xFF234546)
                                    : const Color(0xFFB5D6D4)),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          onPressed:
                              _canSave ? () => _save(isDraft: false) : null,
                          child: Text(
                            _tr('Save Entry', 'حفظ نهائي'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}