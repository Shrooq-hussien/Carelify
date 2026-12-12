# Safety / Assessment / Security changes — notes for the team and the clinical advisor

Branch: `feature/safety-assessment-security` (8 commits on top of `main`).

## What changed
| Area | Before | Now |
|---|---|---|
| Safety question | answer collected, ignored | any positive safety signal opens the Safety Flow |
| Emergency "Call" | `onPressed: () {}` | real `tel:` dialer, bilingual |
| Help access | Profile menu only | "I need help" button on every screen |
| Assessment | 4 ad-hoc questions, no scoring | PHQ-9 + GAD-7 scored, banded, saved |
| Journal password | plain text in SharedPreferences | salted hash in Keystore/Keychain |
| Journal / check-in / assessment data | plain JSON | AES-256 + HMAC, key in Keystore/Keychain |
| Consent | pre-ticked, never saved | OFF by default, saved with timestamps |
| Check-in | saved only a flag; fake streak of 7 | mood + sleep + note saved; real streak |
| Dashboard | placeholder text | real PHQ-9/GAD-7 + mood trends, safety shown in its own card |
| Onboarding | Skip bypassed the disclaimer | disclaimer cannot be skipped |

## MUST be reviewed by the clinical advisor before any real user
1. Hotline numbers + wording in `lib/safety/safety_resources.dart` and `safety_flow_screen.dart`.
2. Arabic wording of PHQ-9/GAD-7 in `lib/core/clinical/instruments.dart` (replace with a validated Arabic version).
   The ENGLISH wording was checked item by item against the official PHQ-9 / GAD-7 forms (including the unscored
   "how difficult have these problems made it..." question, asked only if at least one item is above 0).
   Licence statement on the official forms: "No permission required to reproduce, translate, display or distribute."
   Record that in the SRS FR-SCR-005 compliance log.
3. Phrase lists in `lib/core/clinical/risk_detector.dart` (false negatives AND false positives).
4. Result wording in `assessment_questions_screen.dart` (`_recommendation`).
5. Licensing/terms of every instrument (SRS FR-SCR-005). The custom "how safe do you feel" question is
   NOT a validated instrument; replace/extend with an approved safety screen (C-SSRS-style) when licensed.

## Not done yet (needs input or other people)
- Bipolar/psychosis pre-screen (FR-SCR-003) and PC-PTSD-5 trauma gate (FR-SCR-004): need advisor-approved items.
- Backend: all repositories (`*_repository.dart`, `SafetyService`, `ConsentRepository`) are the seam where API calls go.
- Voice recordings are still unencrypted audio files.
- Journal password is 4+ characters and has no lockout after repeated failures.
- No iOS folder yet (`flutter create --platforms=ios .`).
- Not compiled by the author: run `flutter pub get && flutter analyze && flutter test` first.
