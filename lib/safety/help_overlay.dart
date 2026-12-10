import 'package:flutter/material.dart';

import 'safety_service.dart';

/// Always-visible "I need help now" button (SRS FR-SAF-003, FR-CHK-003).
///
/// Wrapped around the whole app via MaterialApp.builder, so it is reachable
/// in ONE tap from every screen. It does NOT depend on any detection logic.
///
/// It hides itself while the keyboard is open (so it never covers a text
/// field) and while the Safety Flow itself is showing.
///
/// TODO(design): adjust [_bottomOffset] if it overlaps the bottom navigation
/// bar on your target devices (I could not run the UI when writing this).
class HelpOverlay extends StatelessWidget {
  final Widget child;
  final Locale locale;
  const HelpOverlay({super.key, required this.child, required this.locale});

  static const double _bottomOffset = 96;

  @override
  Widget build(BuildContext context) {
    final bool isAr = locale.languageCode == 'ar';
    final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Stack(
        children: [
          child,
          ValueListenableBuilder<bool>(
            valueListenable: SafetyService.helpButtonVisible,
            builder: (context, visible, _) {
              if (!visible || keyboardOpen) return const SizedBox.shrink();
              return PositionedDirectional(
                end: 12,
                bottom: _bottomOffset,
                child: Material(
                  color: const Color(0xFFDC2626),
                  elevation: 4,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => SafetyService.open(trigger: 'help_button'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.favorite,
                              color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            isAr ? 'أحتاج مساعدة' : 'I need help',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                decoration: TextDecoration.none),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
