import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'safety_resources.dart';
import 'safety_service.dart';

/// Calm, non-alarmist crisis screen (SRS FR-SAF-005/006, Handbook Ch. 9.3-9.4).
///
/// Copy rules (do not change without clinical advisor review):
///  * validate the feeling without dwelling on distressing content
///  * NO open-ended exploratory questions
///  * NO attempt to "treat" the moment with CBT technique
///  * do NOT promise confidentiality or what authorities will do
///  * never leave a dead end: always offer a next step
///  * leaving requires an explicit tap; nothing resumes automatically
class SafetyFlowScreen extends StatefulWidget {
  final String trigger;
  const SafetyFlowScreen({super.key, this.trigger = 'manual'});

  @override
  State<SafetyFlowScreen> createState() => _SafetyFlowScreenState();
}

class _SafetyFlowScreenState extends State<SafetyFlowScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SafetyService.helpButtonVisible.value = false;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SafetyService.helpButtonVisible.value = true;
    });
    super.dispose();
  }

  Future<void> _call(String number, bool isAr) async {
    final uri = Uri(scheme: 'tel', path: number);
    var launched = false;
    try {
      launched = await launchUrl(uri);
    } catch (_) {
      launched = false;
    }
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isAr
              ? 'تعذّر فتح الاتصال. يمكنك الاتصال يدوياً بالرقم $number'
              : 'Could not open the dialer. You can dial $number manually.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    String tr(String en, String ar) => isAr ? ar : en;

    return Scaffold(
        backgroundColor: const Color(0xFFF0F7F7),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
            children: [
              const Icon(Icons.favorite_border_rounded,
                  size: 64, color: Color(0xFF139A9A)),
              const SizedBox(height: 18),
              Text(
                tr("You're not alone", 'أنت لست وحدك'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B365D)),
              ),
              const SizedBox(height: 12),
              Text(
                tr(
                  'It sounds like things may feel really heavy right now. That is real, and you deserve support. Reaching out to someone you trust, or to one of the services below, can help.',
                  'يبدو أن الأمور ثقيلة جداً عليك الآن. مشاعرك حقيقية وأنت تستحق الدعم. التواصل مع شخص تثق به أو مع إحدى الجهات أدناه قد يساعدك.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15, height: 1.5, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFEE2E2)),
                ),
                child: Text(
                  tr(
                    'If you think you might act on thoughts of harming yourself, or someone is in immediate danger, please call emergency services now.',
                    'إذا كنت تفكر في إيذاء نفسك أو تخشى أن تتصرف بناءً على هذه الأفكار، أو إذا كان أحد في خطر مباشر، يرجى الاتصال بالطوارئ الآن.',
                  ),
                  style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF991B1B)),
                ),
              ),
              const SizedBox(height: 18),
              for (final r in defaultSafetyResources) ...[
                _ResourceCard(
                  name: isAr ? r.nameAr : r.nameEn,
                  note: isAr ? r.noteAr : r.noteEn,
                  number: r.number,
                  callLabel: tr('Call', 'اتصل'),
                  onCall: () => _call(r.number, isAr),
                ),
                const SizedBox(height: 12),
              ],
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.people_outline,
                        color: Color(0xFF139A9A)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tr(
                          'Is there someone near you, a friend or family member, you could call or sit with right now? You do not have to explain everything.',
                          'هل هناك شخص قريب منك، صديق أو أحد أفراد العائلة، يمكنك الاتصال به أو الجلوس معه الآن؟ لا يلزم أن تشرح كل شيء.',
                        ),
                        style: const TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: Color(0xFF334155)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                tr(
                  'Carelify is a self-help app, not an emergency service. It cannot contact anyone for you.',
                  'كارِلايفي تطبيق للدعم الذاتي وليس خدمة طوارئ، ولا يستطيع الاتصال بأحد نيابةً عنك.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF139A9A)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(
                    tr("I'm okay for now", 'أنا بخير الآن'),
                    style: const TextStyle(
                        color: Color(0xFF139A9A),
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  final String name;
  final String note;
  final String number;
  final String callLabel;
  final VoidCallback onCall;
  const _ResourceCard({
    required this.name,
    required this.note,
    required this.number,
    required this.callLabel,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B365D))),
                const SizedBox(height: 2),
                Text(number,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF139A9A))),
                const SizedBox(height: 2),
                Text(note,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF139A9A),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: onCall,
            icon: const Icon(Icons.phone, color: Colors.white, size: 16),
            label: Text(callLabel,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
