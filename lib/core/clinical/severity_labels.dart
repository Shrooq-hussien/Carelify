import 'instruments.dart';

/// Display names for severity bands (single source for every screen).
/// Wording describes a symptom range, never a diagnosis (Handbook Ch. 1.1).
String bandLabel(SeverityBand b, bool isAr) {
  switch (b) {
    case SeverityBand.minimal:
      return isAr ? 'ضئيل' : 'Minimal';
    case SeverityBand.mild:
      return isAr ? 'خفيف' : 'Mild';
    case SeverityBand.moderate:
      return isAr ? 'متوسط' : 'Moderate';
    case SeverityBand.moderatelySevere:
      return isAr ? 'متوسط إلى شديد' : 'Moderately severe';
    case SeverityBand.severe:
      return isAr ? 'شديد' : 'Severe';
  }
}
