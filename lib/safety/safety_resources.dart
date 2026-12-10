/// Crisis resources shown in the Safety Flow (SRS FR-SAF-006, FR-LOC-003).
///
/// These are bundled with the app so they work with NO connectivity
/// (SRS NFR-REL-001). They are plain data so they can later be region-keyed
/// and served by the backend as content-as-configuration (NFR-MAINT-001).
///
/// TODO(clinical): the numbers below came from the original prototype.
/// The clinical advisor must VERIFY every number and wording before any real
/// user sees them, and confirm which regions the pilot covers.
class SafetyResource {
  final String nameEn;
  final String nameAr;
  final String number;
  final String noteEn;
  final String noteAr;
  const SafetyResource({
    required this.nameEn,
    required this.nameAr,
    required this.number,
    required this.noteEn,
    required this.noteAr,
  });
}

const List<SafetyResource> defaultSafetyResources = [
  SafetyResource(
    nameEn: 'Mental Health Helpline',
    nameAr: 'الخط الساخن للصحة النفسية',
    number: '16328',
    noteEn: 'Talk to someone about how you are feeling.',
    noteAr: 'تحدث مع شخص مختص عن ما تشعر به.',
  ),
  SafetyResource(
    nameEn: 'National Emergency Hotline',
    nameAr: 'خط الطوارئ الوطني',
    number: '123',
    noteEn: 'If you or someone else is in immediate danger.',
    noteAr: 'إذا كنت أنت أو شخص آخر في خطر مباشر.',
  ),
];
