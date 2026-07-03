# Acceptance: Terms & Conditions Screen

All criteria are observable behaviors — verify by using the app, not by inspecting code.

## Entry points
- [ ] From signup, tapping the Terms link in the consent text opens the Terms & Conditions screen.
- [ ] From the settings/profile area, a clearly labeled entry opens the same screen.
- [ ] No UI element that references the Terms remains a dead tap.

## Content & reading
- [ ] The screen is titled "Terms & Conditions".
- [ ] Full legal text renders under distinct section headings; the user can scroll from the first section to the last, including a way to contact the company.
- [ ] The screen renders correctly in both light and dark themes.
- [ ] The screen works with the device offline (airplane mode).

## Navigation & state
- [ ] The back affordance returns the user to the screen they came from.
- [ ] Opening Terms from signup and returning preserves any form input already entered.
- [ ] Viewing the screen does not toggle the consent checkbox or alter any account/consent state.

## Quality gate
- [ ] App builds and passes lint/analysis with no new warnings.
- [ ] Existing tests still pass; navigation to/from the screen is covered by at least one widget/UI test.
