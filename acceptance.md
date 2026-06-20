# Acceptance Criteria: Bluish Background Color

## Visual
- [ ] Light theme scaffold background displays as subtle blue-tinted tone (not cream/warm)
- [ ] Dark theme scaffold background displays as cool dark blue (not warm dark)
- [ ] Blue tint is restrained — not saturated or dominant
- [ ] Background color visible on all screens (home, auth, profile, leaderboard)
- [ ] Cards remain visually distinct from scaffold background

## Accessibility
- [ ] Text on light background meets WCAG AA 4.5:1 contrast ratio
- [ ] Text on dark background meets WCAG AA 4.5:1 contrast ratio
- [ ] Interactive elements maintain visible contrast against blue-tinted background

## Technical
- [ ] `scaffoldBackgroundColor` updated in both `lightTheme` and `darkTheme` getters
- [ ] No hardcoded color references elsewhere override the theme
- [ ] App compiles without errors or warnings
- [ ] Existing theme tests pass (`test/unit/providers/theme_notifier_test.dart`)

## Regression
- [ ] App launch screen renders correctly
- [ ] Bottom nav bar displays properly over new background
- [ ] FAB visibility unaffected
- [ ] Auth screens (login/signup) display correctly
- [ ] Todo list items readable against new background
