# Plan: App Icon for "Productive"

> Planning stage output. The research stage produced no `brief.md`, so this plan
> opens with a synthesized brief (problem + audience) reconstructed from the task
> intent and the app itself, then lays out the concrete production plan.

## 0. Brief (reconstructed)

- **Product:** *Productive* — a gamified personal productivity / todo app (todos,
  streaks, leaderboard, profile). Cross-platform; Flutter is the lead client.
- **Problem:** No distinctive, system-ready app icon. We need a single mark that
  reads instantly at 24px, survives platform masking (iOS squircle, Android
  adaptive), and signals "get things done + a little game."
- **Audience:** Self-improvers and habit-builders, 18–40, mobile-first, who
  judge an app's credibility partly by its home-screen icon among dozens of others.
- **Positioning words:** focused, momentum, satisfying, light-hearted-not-childish.
- **Success = the icon is** recognizable in a crowded home screen, on-brand with the
  app's accent color, and ships as a complete platform asset set with zero clipping.

## 1. Concept Directions (3 to explore, narrow to 1)

| # | Direction | Idea | Why it fits | Risk |
|---|-----------|------|-------------|------|
| A | **Checkmark-momentum** | A bold check that arcs upward into a motion swoosh | Universal "done" + forward progress | Checkmarks are common — must own it via the arc/motion |
| B | **Rising bar / streak** | Three ascending rounded bars forming an abstract "P" | Conveys streaks & leaderboard, ownable letterform | Can read as generic chart/analytics |
| C | **Focus dot** | A single filled dot inside a ring (target/"one thing") | Calm, focus-mode, very legible tiny | Less obviously "productivity" |

Recommendation: **lead with A (checkmark-momentum)**, keep B as the fallback if A
tests as too generic. C is held as a future "Focus mode" sub-mark, not the primary.

## 2. Visual System

- **Construction:** design on a 1024×1024 master, inside Apple/Android safe grid.
  Keep all critical shape within the **center 80% safe zone** (≈819px) so adaptive
  masking and the iOS squircle never clip the mark.
- **Form language:** one dominant shape, rounded geometric, 2px-equivalent optical
  consistency, no thin strokes (vanish at 24–48px), no text/wordmark in the icon.
- **Color:** pull the app accent as the hero. Primary mark on a solid or subtle
  vertical-gradient field; one accent + one neutral, max two hues. Provide a
  light-bg and dark-bg variant. (Confirm exact hex against
  `lib/core/theme/app_theme.dart` seed before final export.)
- **Depth:** flat with at most a soft single-direction gradient. No skeuomorphic
  shadows (Android/iOS add their own).

## 3. Legibility Gates (every candidate must pass)

- [ ] Reads correctly at **24, 48, 120, 1024 px**.
- [ ] Reads in **1-bit silhouette** (still identifiable with color removed).
- [ ] Survives **iOS squircle** + **Android circle/rounded-rect/squircle** masks.
- [ ] Distinct from the current top-10 productivity icons (Todoist, TickTick,
      Things, Habitica, Notion) — no accidental near-clone.

## 4. Deliverables (export set)

- **Master:** `icon_master.svg` (vector source of truth) + `icon_1024.png`.
- **iOS:** `AppIcon.appiconset` — single 1024 marketing + required sizes via the
  Flutter `flutter_launcher_icons` pipeline.
- **Android:** adaptive icon = `ic_launcher_foreground` + `ic_launcher_background`
  (+ legacy `mipmap` fallbacks), monochrome layer for Android 13+ themed icons.
- **Web/PWA:** `favicon.png` (512, 192) + maskable variant.
- **Store/marketing:** 1024 on light and on dark, plus a transparent-bg PNG for decks.
- **Config:** `flutter_launcher_icons` block in `pubspec.yaml` so the set regenerates
  from one master.

## 5. Production Workflow

1. Lock the hero accent hex from the app theme.
2. Sketch A/B/C as flat vectors (low-fi), screenshot each at 48px on a real home
   screen mockup.
3. Internal pick of 1 direction against the Section 3 gates.
4. Refine the winner: optical alignment, gradient, light/dark fields.
5. Build master SVG → export PNG set → wire `flutter_launcher_icons`.
6. Generate on device/emulator, eyeball iOS + Android masking, fix safe-zone clipping.
7. Hand the chosen concept + final assets to the **spec** stage.

## 6. Tooling

- Design: vector editor (Figma/Illustrator/Inkscape) → SVG/PNG.
- Pipeline: `flutter_launcher_icons` (single config regenerates all platform sizes).
- Optional AI ideation only at the low-fi sketch step; final master is hand-built
  vector so it stays crisp and editable.

## 7. Open Questions for Spec Stage

- Exact brand accent hex + whether a gradient is approved.
- Is a monochrome themed-icon layer in scope for v1?
- Wordmark/lockup needed separately, or icon-only for now?

## 8. Out of Scope

- Full brand identity, splash screen, in-app illustration system.
- Wordmark / typography exploration (icon-only this round).
- App Store screenshot design.

---
**Next stage (spec):** take Direction A (fallback B), the legibility gates, and the
deliverable list above, and write the final deliverable spec — exact sizes, hex
values, file names, and the `flutter_launcher_icons` config.
