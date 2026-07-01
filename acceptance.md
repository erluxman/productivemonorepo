# Acceptance Criteria: App Icon for "Productive"

## Concept & brand
- [ ] Mark is the checkmark-momentum concept (Direction A) — bold check + upward swoosh
- [ ] Hero field is brand teal `#06D6A0`; no hues outside teal `#06D6A0`, pink `#F74F93`, and neutrals
- [ ] Any gradient is same-hue single-direction (`#06D6A0 → #05B487`) — not multi-hue
- [ ] No text/wordmark, no thin strokes, no baked skeuomorphic shadow

## Legibility gates
- [ ] Reads as a checkmark at 24, 48, 120, and 1024 px
- [ ] Still identifiable as a check in 1-bit silhouette (color removed)
- [ ] Critical shape stays inside the 80% safe zone — no clipping under iOS squircle
- [ ] No clipping under Android circle / rounded-rect / squircle adaptive masks
- [ ] Not a near-clone of Todoist, TickTick, Things, Habitica, or Notion

## Deliverables present
- [ ] `assets/icon/icon_master.svg` vector source committed
- [ ] `icon_1024.png` (full-bleed, no alpha), `icon_foreground_432.png`, `icon_monochrome_432.png` present
- [ ] Marketing set: light-bg, dark-bg, and transparent 1024 PNGs
- [ ] iOS `AppIcon.appiconset` generated incl. 1024 marketing slot, no alpha
- [ ] Android legacy mipmaps + adaptive foreground/background + monochrome generated
- [ ] Web/PWA favicon + 192/512 + maskable variants generated

## Technical
- [ ] `flutter_launcher_icons` dev dependency + config block added to `pubspec.yaml`
- [ ] `dart run flutter_launcher_icons` completes with no errors
- [ ] `adaptive_icon_background` = `#06D6A0`; `remove_alpha_ios: true` set
- [ ] App builds and launches on iOS + Android showing the new icon on the home screen

## Regression
- [ ] Android 13+ themed (monochrome) icon renders correctly, not a blank/full square
- [ ] Home-screen icon visually distinct from adjacent app icons at real device size
- [ ] No leftover default Flutter icon in any platform folder
