# Spec: App Icon for "Productive"

> Final deliverable spec. Derives from the planning stage (`.bridza/.../planning/outputs/plan.md`).
> Chosen concept: **Direction A — Checkmark-momentum** (fallback: Direction B, rising bars).
> Brand hex locked against `productive_flutter/lib/core/theme/app_theme.dart`.

## 1. Concept (locked)

A single bold **checkmark** whose upstroke extends past the tick and arcs upward into
a short **motion swoosh** — "done" + forward momentum. One dominant shape, rounded
geometric, no text, no thin strokes.

- Silhouette must still read as a check when color is removed (1-bit test).
- The swoosh tip is the only place the secondary hue is allowed (see color).

## 2. Brand color (locked from app theme)

| Role | Hex | Source |
|------|-----|--------|
| Hero / primary | `#06D6A0` (teal-mint) | `app_theme.dart` `seedColor` / `primary` |
| Secondary accent | `#F74F93` (pink) | `app_theme.dart` `secondary` |
| Neutral dark | `#1A1410` | dark scaffold bg |
| Neutral light | `#FFF5EB` | light scaffold bg |

**Max two hues in the mark.** Rules:
- Checkmark stroke: white `#FFFFFF` (light-bg field) or `#FFF5EB` (on dark).
- Background field: teal, either **solid `#06D6A0`** or **approved vertical gradient
  `#06D6A0` (top) → `#05B487` (bottom)** — same-hue, ~10% darker, single direction only.
- Swoosh tip accent: `#F74F93`, optional, ≤15% of the mark's area. If it hurts the
  24px silhouette, drop it — teal-only is acceptable and preferred at small sizes.
- No skeuomorphic shadows; platforms add their own.

## 3. Construction

- Master canvas **1024×1024**.
- All critical shape inside the **center 80% safe zone (≈819×819, 102.4px margin each
  side)** so iOS squircle and Android adaptive masks never clip the check.
- Android adaptive foreground authored on a **432×432** viewport with the mark inside
  the inner **66% safe circle**; background is a full-bleed 108dp layer.
- Optical (not metric) centering; corner/stroke radii consistent across sizes.

## 4. Legibility gates (all must pass before export)

- [ ] Reads as a checkmark at **24, 48, 120, 1024 px**.
- [ ] Reads in **1-bit silhouette** (color removed).
- [ ] Survives **iOS squircle** and **Android circle / rounded-rect / squircle** masks with no clipping.
- [ ] Not a near-clone of Todoist, TickTick, Things, Habitica, or Notion.

## 5. Deliverables (file names + sizes)

### Source of truth
- `assets/icon/icon_master.svg` — vector master.
- `assets/icon/icon_1024.png` — flat 1024×1024 (full-bleed teal field), no transparency.
- `assets/icon/icon_foreground_432.png` — 432×432, transparent, mark only (Android adaptive fg).
- `assets/icon/icon_monochrome_432.png` — 432×432, transparent, single-color mark for Android 13+ themed icons.

### Generated (via `flutter_launcher_icons`, do not hand-edit)
- **iOS:** full `AppIcon.appiconset` incl. 1024 marketing slot; no alpha, no rounded corners baked in.
- **Android:** `ic_launcher` legacy mipmaps (48–192) + adaptive `ic_launcher_foreground`,
  `ic_launcher_background` (solid `#06D6A0`), `ic_launcher_monochrome`.
- **Web/PWA:** `favicon.png`, `Icon-192.png`, `Icon-512.png`, `Icon-maskable-192.png`, `Icon-maskable-512.png`.

### Marketing (hand-export, not in pipeline)
- `icon_1024_light.png` — mark on `#FFF5EB`.
- `icon_1024_dark.png` — mark on `#1A1410`.
- `icon_1024_transparent.png` — mark only, transparent (decks).

## 6. `flutter_launcher_icons` config

Add `flutter_launcher_icons: ^0.14.1` to `dev_dependencies` in
`productive_flutter/pubspec.yaml`, then add this block (top-level):

```yaml
flutter_launcher_icons:
  image_path: "assets/icon/icon_1024.png"
  min_sdk_android: 21

  android: true
  adaptive_icon_background: "#06D6A0"
  adaptive_icon_foreground: "assets/icon/icon_foreground_432.png"
  adaptive_icon_monochrome: "assets/icon/icon_monochrome_432.png"

  ios: true
  remove_alpha_ios: true

  web:
    generate: true
    image_path: "assets/icon/icon_1024.png"
    background_color: "#06D6A0"
    theme_color: "#06D6A0"
```

Regenerate with: `dart run flutter_launcher_icons` (run in `productive_flutter/`).

## 7. Resolved open questions

- **Gradient:** approved — subtle same-hue vertical `#06D6A0 → #05B487` only.
- **Monochrome themed layer:** in scope for v1 (`adaptive_icon_monochrome`).
- **Wordmark/lockup:** out of scope — icon-only this round.

## 8. Out of scope

- Full brand identity, splash screen, in-app illustrations.
- Wordmark / typography exploration.
- App Store screenshot design.
