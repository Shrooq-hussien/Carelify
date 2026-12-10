import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/app_globals.dart';
import '../core/storage/encrypted_prefs.dart';
import 'safety_flow_screen.dart';

/// Single entry point for showing the Safety Flow and logging safety events
/// (SRS FR-SAF-002, FR-SAF-007).
///
/// Design rules from the Handbook (Ch. 9.3-9.4):
///  * Opening the flow interrupts whatever the user was doing and is never
///    resumed automatically.
///  * Only the TRIGGER TYPE and time are logged here, never the user's words.
///  * The decision to open the flow is deterministic (no AI involved).
///
/// TODO(backend): sync events to the isolated, append-only audit log
/// (FR-SAF-007) and notify a connected clinician if consent allows (FR-SAF-008).
class SafetyService {
  SafetyService._();

  static const String _eventsKey = 'safety_events_v1';
  static bool _open = false;

  /// The floating help button hides itself while the Safety Flow is showing.
  static final ValueNotifier<bool> helpButtonVisible = ValueNotifier<bool>(true);

  static Future<void> logEvent(String trigger) async {
    try {
      final events = await EncryptedPrefs.readList(_eventsKey);
      events.insert(0, {
        'ts': DateTime.now().toIso8601String(),
        'trigger': trigger,
      });
      if (events.length > 200) events.removeRange(200, events.length);
      await EncryptedPrefs.writeList(_eventsKey, events);
    } catch (_) {
      // Logging must never block the user from reaching help.
    }
  }

  /// Opens the Safety Flow on top of the current screen.
  static Future<void> open({required String trigger}) async {
    if (_open) return;
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    _open = true;
    try {
      // Do not await logging: showing help comes first.
      logEvent(trigger);
      await nav.push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/safety'),
          builder: (_) => SafetyFlowScreen(trigger: trigger),
        ),
      );
    } finally {
      _open = false;
    }
  }
}
