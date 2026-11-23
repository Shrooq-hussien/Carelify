import 'package:flutter/material.dart';

class ExercisesScreen extends StatelessWidget {
  final Map<String, dynamic> activityData;

  const ExercisesScreen({super.key, required this.activityData});

  @override
  Widget build(BuildContext context) {
    final bool isAr = Localizations.localeOf(context).languageCode == 'ar';
    final String title = (isAr
                ? activityData['titleAr']
                : activityData['titleEn'])
            ?.toString() ??
        (isAr ? 'تمرين' : 'Exercise');

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Text(
            isAr
                ? 'صفحة التمارين قيد التصميم'
                : 'Exercises screen placeholder',
          ),
        ),
      ),
    );
  }
}