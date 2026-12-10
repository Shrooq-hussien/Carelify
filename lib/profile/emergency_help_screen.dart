import 'package:flutter/material.dart';

import '../safety/safety_flow_screen.dart';

/// Kept so existing navigation keeps working. The old screen had a "Call"
/// button that did nothing and was English-only; it now shows the same
/// bilingual, working Safety Flow used everywhere else.
class EmergencyHelpScreen extends StatelessWidget {
  const EmergencyHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafetyFlowScreen(trigger: 'profile_menu');
  }
}
