# Spec: Add Terms & Conditions Screen

## Context
Flutter app (productive_flutter) with Riverpod state management, Material3 theming, and custom navigation via `NavigationExtension`. No dedicated legal screens exist yet. Signup screen has stub callbacks for Privacy Policy and Terms of Service taps. Profile screen has a settings section with placeholder tiles.

## Intent
Add a Terms & Conditions screen accessible from:
1. Signup screen (TermsCheckbox widget tap callback)
2. Profile screen settings section (new settings tile)

Display full terms content inline (no external URL).

## Proposed Changes

### New Files
- `lib/features/settings/terms_and_conditions_screen.dart`
  - ConsumerWidget or StatelessWidget
  - Scaffold -> SafeArea -> custom header -> ListView with scrollable terms text
  - Header: back button (IconButton with Icons.arrow_back + context.pop()), centered title "Terms & Conditions"
  - Body: Column of Text widgets styled with theme text styles, grouped by section (acceptance, use of service, user obligations, termination, liability, governing law, contact)
  - Use `AppTheme.screenPadding` for consistent padding
  - Theme-aware colors via `Theme.of(context).colorScheme`

### Modified Files
- `lib/features/auth/widgets/terms_checkbox.dart`
  - Wire `onTermsOfServiceTap` callback to navigate to TermsAndConditionsScreen
- `lib/features/auth/signup_screen.dart`
  - Wire `onTermsOfServiceTap` in build method to navigate to TermsAndConditionsScreen
- `lib/features/profile/profile_screen.dart`
  - Add new `_buildSettingsTile` in `_buildSettingsSection` for "Terms & Conditions" with icon `Icons.description`
  - Navigate to TermsAndConditionsScreen on tap

### Navigation Pattern
```dart
context.navigateTo(const TermsAndConditionsScreen());
```
Uses existing `NavigationExtension.navigateTo()` with `MaterialPageRoute`.

### Terms Content (placeholder)
Screen displays static legal text organized into sections:
1. Acceptance of Terms
2. Use of Service
3. User Accounts & Obligations
4. Content & Intellectual Property
5. Termination
6. Limitation of Liability
7. Governing Law & Dispute Resolution
8. Changes to Terms
9. Contact Information

Each section: section heading (titleMedium, bold), paragraph body (bodyMedium). Separated by `SizedBox(height: 16)`.

### Dependencies
No new packages required. Content is displayed inline. If later switching to web URL, `url_launcher` would be needed (out of scope).

## Constraints
- Must follow existing screen patterns (header row, ListView, theme colors)
- Must be accessible (readable text sizes, sufficient contrast)
- Must work in both light and dark themes
- Back button must use `context.pop()` extension
- No hardcoded colors — use `Theme.of(context)` throughout

## Out of Scope
- Privacy Policy screen (separate task)
- External URL / web view implementation
- Localization / i18n
- Fetching terms from backend/API
- Version tracking or acceptance logging
- Animations or transitions beyond default MaterialPageRoute fade
