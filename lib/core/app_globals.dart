import 'package:flutter/material.dart';

/// Lets non-widget code (e.g. SafetyService) open a screen from anywhere.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
