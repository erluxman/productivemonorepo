# Acceptance Criteria: Terms & Conditions Screen

## Navigation
- [ ] Tapping "Terms of Service" link in signup screen TermsCheckbox opens TermsAndConditionsScreen
- [ ] Tapping "Terms & Conditions" tile in profile screen settings opens TermsAndConditionsScreen
- [ ] Back button returns to previous screen (signup or profile)
- [ ] Navigation uses existing `context.navigateTo()` pattern

## Visual
- [ ] Screen displays "Terms & Conditions" title in header
- [ ] Header has back button (Icons.arrow_back) on left, centered title
- [ ] Content is scrollable (ListView or SingleChildScrollView)
- [ ] All 9 sections are present with headings and body text
- [ ] Section headings use titleMedium style with bold weight
- [ ] Body text uses bodyMedium style
- [ ] Consistent padding using AppTheme.screenPadding (16px)
- [ ] Sections separated by adequate spacing (SizedBox or padding)

## Theming
- [ ] Scaffold uses Theme.of(context).scaffoldBackgroundColor
- [ ] Text colors adapt to light/dark theme via colorScheme
- [ ] Header matches pattern used in ProfileScreen and LeaderboardScreen
- [ ] No hardcoded color values

## Accessibility
- [ ] All text meets WCAG AA contrast ratios against scaffold background
- [ ] Text is readable at minimum 14px (bodyMedium)
- [ ] Screen is navigable via keyboard/switch access (standard Flutter behavior)
- [ ] Semantic labels present on interactive elements

## Technical
- [ ] File created at `lib/features/settings/terms_and_conditions_screen.dart`
- [ ] No new dependencies added to pubspec.yaml
- [ ] App compiles without errors or warnings
- [ ] No lint violations in new/modified files
- [ ] Existing tests pass (no regressions)

## Integration
- [ ] TermsCheckbox on signup screen navigates correctly (callback wired)
- [ ] Profile settings tile appears with Icons.description icon
- [ ] Profile settings tile navigates correctly (callback wired)
- [ ] Navigation does not break auth flow or home screen navigation

## Content
- [ ] All 9 sections present: Acceptance, Use of Service, User Accounts, Content & IP, Termination, Liability, Governing Law, Changes to Terms, Contact
- [ ] No placeholder text remains ("lorem ipsum", "TODO", etc.)
- [ ] Language is clear and readable (not legalese beyond necessity)
