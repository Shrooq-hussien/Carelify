import 'package:flutter/material.dart';

class BreathingScreen extends StatelessWidget {
  final Map<String, dynamic> activityData;

  const BreathingScreen({super.key, required this.activityData});

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final String title = (isAr
                ? activityData['titleAr']
                : activityData['titleEn'])
            ?.toString() ??
        (isAr ? 'تمرين تنفس' : 'Breathing');

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Text(
            isAr
                ? 'صفحة التنفس قيد التصميم'
                : 'Breathing screen placeholder',
          ),
        ),
      ),
    );
  }
}