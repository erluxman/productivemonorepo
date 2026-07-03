# Spec: Terms & Conditions Screen

## Intent
Users must be able to read the app's Terms & Conditions from within the app. Today the places that reference the Terms (signup consent, settings) lead nowhere.

## User stories
- As a person signing up, when I tap the "Terms" link in the consent text, I can read the full Terms & Conditions before agreeing.
- As a signed-in user, I can find and open the Terms & Conditions from the settings/profile area at any time.

## Behavior
1. **Entry points.** Every existing UI element that names the Terms (signup consent link, settings entry) opens this screen. No new entry points are invented; no existing one is left dead.
2. **Content.** The screen shows the full legal text, organized under clear section headings so it is scannable (e.g. acceptance of terms, permitted use, accounts, intellectual property, termination, liability, governing law, changes to terms, contact). Content ships with the app — reading the Terms must work offline.
3. **Reading experience.** The text is scrollable end to end, legible at the app's standard text styles, and respects the user's theme (light/dark) and safe areas.
4. **Navigation.** The screen has a visible title identifying it as Terms & Conditions and an obvious way back. Leaving the screen returns the user exactly where they came from, with any in-progress state (e.g. a partially filled signup form) intact.
5. **No side effects.** Opening or closing the screen changes nothing about the user's account or consent state. Reading is not agreeing — the existing consent checkbox remains the sole agreement mechanism.

## Constraints
- Follow the app's existing screen conventions (header, spacing, typography); this screen should feel native to the app, not bolted on.
- No network dependency, no analytics events, no new permissions.

## Out of scope
- Privacy Policy (separate screen, separate task).
- Fetching terms from a backend / versioning of terms.
- Recording or timestamping user acceptance.
- Localization of the legal text.
