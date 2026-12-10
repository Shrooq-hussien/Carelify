import 'package:flutter/material.dart';

import '../core/clinical/risk_detector.dart';
import 'safety_service.dart';

/// Gentle prompt shown when free text sounds heavy (SRS FR-SAF-004).
///
/// It is deliberately soft: it OFFERS support options, it does not accuse,
/// diagnose, or interrogate (Handbook Ch. 9.4). Detection is only an
/// additive safety net; the always-visible help button never depends on it.
class RiskPrompt {
  RiskPrompt._();

  /// Call after the user submits free text (journal, check-in note, chat).
  /// Does nothing if the text does not look concerning.
  static Future<void> maybeShow(
    BuildContext context,
    String text, {
    String trigger = 'free_text',
  }) async {
    if (RiskDetector.assess(text) == RiskLevel.none) return;
    if (!context.mounted) return;

    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    String tr(String en, String ar) => isAr ? ar : en;

    final wantsSupport = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(tr('Checking in with you', 'نطمئن عليك')),
        content: Text(
          tr(
            'Some of what you wrote sounds really heavy. You do not have to carry it alone. Would you like to see some support options?',
            'بعض ما كتبته يبدو ثقيلاً جداً. لا يجب أن تتحمله وحدك. هل تود الاطلاع على بعض خيارات الدعم؟',
          ),
          style: const TextStyle(height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(tr("I'm okay for now", 'أنا بخير الآن')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF139A9A), elevation: 0),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tr('Show support options', 'عرض خيارات الدعم'),
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (wantsSupport == true) {
      await SafetyService.open(trigger: trigger);
    } else {
      // Log that the prompt fired and was dismissed (trigger type only).
      await SafetyService.logEvent('${trigger}_prompt_dismissed');
    }
  }
}
