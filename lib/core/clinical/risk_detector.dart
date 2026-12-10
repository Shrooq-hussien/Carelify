// Conservative free-text risk detector (SRS FR-SAF-004, Handbook Ch. 9.5).
//
// IMPORTANT DESIGN RULES (do not weaken without clinical advisor sign-off):
//  * It only LOWERS the threshold for offering support. It is never the only
//    safety mechanism: the always-visible help button and the structured
//    safety questions do not depend on it.
//  * It must never auto-diagnose or label the user. A hit only offers a
//    gentle "would you like support options?" prompt.
//  * Keyword matching is crude: it WILL miss disclosures (false negatives)
//    and WILL over-trigger sometimes (false positives).
//
// TODO(clinical): the phrase lists below are a development starting point
// (English + Egyptian/Gulf/MSA Arabic). The clinical advisor must review and
// extend them, and the false-positive / false-negative rate must be tracked
// during the pilot (SRS section 18).
//
// Pure Dart on purpose (unit-testable, no Flutter imports).

enum RiskLevel { none, possible }

class RiskDetector {
  RiskDetector._();

  /// Strips Arabic diacritics/tatweel and unifies common letter variants so
  /// that spelling differences do not defeat matching.
  static String normalize(String input) {
    var s = input.toLowerCase();
    s = s.replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '');
    s = s
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('’', "'");
    return s;
  }

  // Phrases that indicate risk unless directly negated ("I don't want to die").
  static final List<RegExp> _direct = [
    // English
    RegExp(r'\bkill(ing)? myself\b'),
    RegExp(r'\bend(ing)? my (own )?life\b'),
    RegExp(r'\btake my own life\b'),
    RegExp(r'\bsuicid'),
    RegExp(r'\b(want|wanna) to die\b'),
    RegExp(r'\bwish i (was|were) (dead|never born)\b'),
    RegExp(r'\bbetter off (dead|without me)\b'),
    RegExp(r'\b(hurt|harm|cut|cutting) myself\b'),
    RegExp(r'\bself[- ]?harm'),
    RegExp(r'\bend it all\b'),
    RegExp(r'\bno reason to (live|go on)\b'),
    // Arabic (already in normalized form)
    RegExp(r'نتحا?ر'), // انتحر / انتحار / الانتحار / هنتحر
    RegExp(r'اقتل نفسي'),
    RegExp(r'(عايز|عايزه|عاوز|عاوزه|نفسي|اتمني|اريد|ابي|ابغي|حابب|حابه)\s+(ان\s+)?(اموت|الموت)'),
    RegExp(r'(اذي|اؤذي|اجرح|اقطع)\s+نفسي'),
    RegExp(r'(اخلص علي نفسي|انهي حياتي|انهي حياه)'),
    RegExp(r'مفيش (داعي|فايده) (اعيش|من حياتي)'),
  ];

  // Phrases that indicate risk ONLY when negated ("I don't want to live").
  static final List<RegExp> _riskWhenNegated = [
    RegExp(r'\bwant to (live|be alive|be here)\b'),
    RegExp(r'(عايز|عايزه|عاوز|عاوزه|ابي|ابغي|حابب|حابه|اريد)\s+(ان\s+)?(اعيش|العيش|استمر)'),
    RegExp(r'(عايز|عايزه|عاوز|عاوزه)\s+(افضل|ابقي)\s+(عايش|عايشه)'),
  ];

  static final RegExp _enNegation = RegExp(r"(don'?t|do not|dont|never|not|no longer|cant|can'?t)\b[^.!?,;]*$");
  static final RegExp _arNegation = RegExp(r'(مش|ما|لا|مبقاش|مبقتش)\s+[^.!?,;؟،]*$');

  // Common idioms that produce false positives.
  static final List<RegExp> _idioms = [
    RegExp(r'dying (of|from) laugh'),
    RegExp(r'dying laughing'),
    RegExp(r'\bdying to\b'),
    RegExp(r'kill myself laughing'),
    RegExp(r'(اموت|موت) من (الضحك|الكسوف|الجوع)'),
  ];

  static bool _negated(String s, int matchStart) {
    final start = matchStart > 30 ? matchStart - 30 : 0;
    final before = s.substring(start, matchStart);
    return _enNegation.hasMatch(before) || _arNegation.hasMatch(before);
  }

  static RiskLevel assess(String text) {
    if (text.trim().isEmpty) return RiskLevel.none;
    final s = normalize(text);

    for (final idiom in _idioms) {
      if (idiom.hasMatch(s)) {
        // Idiom present: only continue if a *different* strong phrase exists.
        final stripped = s.replaceAll(idiom, ' ');
        return _scan(stripped);
      }
    }
    return _scan(s);
  }

  static RiskLevel _scan(String s) {
    for (final re in _direct) {
      for (final m in re.allMatches(s)) {
        if (!_negated(s, m.start)) return RiskLevel.possible;
      }
    }
    for (final re in _riskWhenNegated) {
      for (final m in re.allMatches(s)) {
        if (_negated(s, m.start)) return RiskLevel.possible;
      }
    }
    return RiskLevel.none;
  }
}
