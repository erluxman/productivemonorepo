# Spec: Change Background Color to Bluish Tone

## Context
Flutter app with light/dark theming system defined in `lib/core/theme/app_theme.dart`.

## Current State
- Light scaffold background: `Color(0xFFFFF5EB)` (warm cream)
- Dark scaffold background: `Color(0xFF1A1410)` (warm dark tone)

## Intent
Replace current scaffold background colors with subtle blue-tinted tones. Keep the shift restrained — "little bluish", not saturated.

## Proposed Changes

### Light Theme
- Change `scaffoldBackgroundColor` from warm cream to cool light blue
- Recommended: `Color(0xFFF0F4F8)` (subtle blue-gray) or `Color(0xFFE8F0FE)` (light blue tint)

### Dark Theme
- Change `scaffoldBackgroundColor` from warm dark to cool dark blue
- Recommended: `Color(0xFF0D1117)` (GitHub-style dark blue) or `Color(0xFF161B22)` (cool charcoal blue)

### Files Modified
- `lib/core/theme/app_theme.dart`

## Constraints
- Must maintain sufficient contrast with existing card colors (white in light, black in dark)
- Must not break accessibility (WCAG AA contrast ratios)
- Must work with existing `ColorScheme.fromSeed` generation
- Blue tint should be subtle, not dominant

## Out of Scope
- Card background colors
- Color scheme seed/primary/secondary colors
- Other screen-level overrides
