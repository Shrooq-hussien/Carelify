import 'package:carelify/core/app_globals.dart';
import 'package:carelify/safety/help_overlay.dart';
import 'package:carelify/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // <--- إضافة هذا السطر
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('en'));

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isDark = prefs.getBool('is_dark_mode') ?? false;
  String langCode = prefs.getString('language_code') ?? 'en';

  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  localeNotifier.value = Locale(langCode);

  runApp(const CarelifyApp());
}

class CarelifyApp extends StatelessWidget {
  const CarelifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return ValueListenableBuilder<Locale>(
          valueListenable: localeNotifier,
          builder: (context, currentLocale, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Carelify',
              navigatorKey: appNavigatorKey,
              // Always-visible "I need help" button on every screen (FR-SAF-003).
              builder: (context, child) => HelpOverlay(
                locale: currentLocale,
                child: child ?? const SizedBox.shrink(),
              ),

              themeMode: currentMode,
              theme: ThemeData.light().copyWith(
                scaffoldBackgroundColor: const Color(0xFFF8FAFC),
                colorScheme: const ColorScheme.light(primary: Color(0xFF139A9A)),
              ),
              darkTheme: ThemeData.dark().copyWith(
                scaffoldBackgroundColor: const Color(0xFF0F172A),
                colorScheme: const ColorScheme.dark(primary: Color(0xFF139A9A)),
              ),

              locale: currentLocale,
              supportedLocales: const [
                Locale('en'),
                Locale('ar'),
              ],

              // ⬇️ أضيفي هذا الجزء لحل مشكلة MaterialLocalizations فوراً ⬇️
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],

              home: const SplashScreen(),
            );
          },
        );
      },
    );
  }
}