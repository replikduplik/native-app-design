---
name: native-app-design
description: Distinctive, polished app UI with fluid motion for native and cross-platform apps (SwiftUI, Flutter, Compose, React Native, Tauri/Electron), with tools to screenshot and review motion frame by frame. Use instead of frontend-design when the UI isn't a web page.
---

# App Design — distinctive, fluid, native-feeling

Approach this as the design lead of a studio whose apps win design awards: interfaces people want to touch, where every button reacts, every transition explains itself, and the whole thing has a recognisable character. Not a website in a window, not a stock template, not a demo reel of effects either: **striking and well-made at the same time**. Respond in the user's language; write code, identifiers and comments in English.

This skill is framework-agnostic. Section 9 maps the ideas to SwiftUI, Flutter, Jetpack Compose, React Native and desktop web stacks (Tauri/Electron). Section 11 explains how to actually *see* the result, including motion, with the scripts in this folder.

## 1. Ground the design in the product

Before designing, pin down in 3–4 lines (propose them if the brief doesn't say, and confirm):
- **Subject and user**: who opens this app, how often, for how long, on what device.
- **Primary job**: the one task the main screen must make fast and pleasant.
- **Platforms + framework + minimum OS**: decides which components, materials and animation APIs are available.
- **Data shape**: how many records, which fields matter at a glance.
- **Mood**: 3 adjectives for how it should feel (e.g. "calm, precise, warm" vs "energetic, bold, playful"). Every later choice gets checked against these.

Distinctive choices come from the subject's world: its vocabulary, materials, rhythms and objects.

## 2. The design plan (Pass 1)

Show it to the user before a large build.
- **Color**: accent + 4–6 named colors with light *and* dark values; which carry status, which are surfaces. Rich color is welcome (gradients, mesh gradients, tinted surfaces) when it has a job: depth, focus, brand, state.
- **Type**: roles (display, title, body, caption, figures). One expressive moment (a big display number, a rounded or serif display style, a custom face) is allowed; everything else stays on a clear scale that respects the user's text size setting. Tabular/monospaced digits for numbers.
- **Shape and depth**: corner radii by hierarchy (concentric: inner radius = outer radius − padding), elevation levels, which surfaces are materials/blur.
- **Motion system**: 3–4 named springs (see §4) and which interactions use which.
- **Structure**: ASCII wireframes of the main screens per platform.
- **Signature element**: the one thing people will remember (a morphing action button, a living dashboard header, a card stack, a timeline that scrubs). Spend boldness here; keep the rest disciplined.

**Review** the plan against §7 and the brief: if a part is what you'd produce for any similar app, revise it and say what changed and why.

For a new direction, a quick HTML prototype of the main screen and the signature motion is a cheap way to agree on the look before building natively; review it with `web_capture.py` (§11) and say it's a sketch.

## 3. Fluid buttons and controls

Every interactive element has a complete life cycle. Design all states, not just the resting one:

| State | Treatment |
|---|---|
| Rest | Clear affordance: fill, tint or border by importance (one primary per screen) |
| Hover (pointer) | Subtle lift or tint shift, 120–180 ms; on iPad/Mac, pointer effects |
| Press | Immediate response (< 50 ms): scale to ~0.96–0.97, slight darken or brightness shift, optional haptic on touch |
| Release | Spring back with slight overshoot (snappy spring) — the release is what feels alive |
| Loading | The button keeps its size and morphs: label crossfades to a spinner or progress, width can shrink to a pill/circle |
| Success / error | Morph to a checkmark or shake (3 small oscillations, 300 ms) plus haptic; return to rest or move to the next state |
| Disabled | Lower contrast but still legible; explain why nearby if not obvious |
| Focus (keyboard) | Visible focus ring, never removed |

Fluid patterns to reach for when they serve the job:
- **Morphing**: a FAB that expands into a menu or sheet; a "+" that becomes a compose card; a search icon that grows into a field (shared-element / matched-geometry transitions).
- **Content transitions**: numbers that roll, icons that morph between states, labels that crossfade instead of jumping.
- **Gesture-driven UI**: drag to dismiss, swipe actions with rubber-banding, long-press previews; follow the finger 1:1, then hand off to a spring with the gesture's velocity.
- **Interruptible animation**: any animation can be reversed mid-flight by a new touch; never lock the UI while animating.
- **Haptics** (touch devices): light impact on press of key actions, success/warning on outcomes, selection ticks on pickers. Sparingly.
- **Liquid/glass materials**: on platforms that have them (e.g. Apple's Liquid Glass on the 26 releases), use the system material for floating controls and toolbars, not for content.

## 4. Motion system

Use springs, not linear/ease curves, for anything spatial. Define named presets and reuse them:
- **snappy** (buttons, toggles): fast response (~0.25–0.3 s), light bounce
- **smooth** (navigation, sheets, layout changes): ~0.4–0.5 s, no bounce
- **bouncy** (celebration, the signature moment only): ~0.5 s, visible overshoot
- **gentle** (background, ambient): slow, no bounce, low amplitude

Rules:
- Motion answers the user or explains a change (where did it go, what's new, what's connected). One orchestrated entrance beats every element fading in.
- Stagger lists by 20–40 ms per item, capped (max ~8 items animate).
- Animate transform and opacity; avoid animating layout-heavy properties every frame.
- Target 60/120 fps; test on a real or mid-range device.
- Respect reduce-motion: replace movement with crossfades, keep state feedback.

## 5. Making it eye-catching, with quality

- **Depth**: layered surfaces (background → content → floating controls) with consistent elevation; soft shadows tinted from the surface, not generic grey.
- **Light and texture**: a subtle gradient or mesh gradient in a hero/header, gentle grain on large flat areas, highlights on glossy controls. One atmosphere, consistent across screens.
- **Typography as design**: one confident display moment per screen (a large number, a name, a date), the rest calm.
- **Iconography**: one icon family, one weight, one rendering style. Animated icons for state changes.
- **Empty states and onboarding**: illustrated or animated, with a clear first action — often the most memorable screens.
- **Details that signal quality**: concentric corners, optical alignment of icons, consistent 4/8 pt spacing, no orphan words in titles, skeleton loaders that match the real layout, smooth keyboard avoidance.

## 6. Platform behaviour

Striking does not mean foreign. Keep platform conventions for navigation, back gestures, text fields, menus, sheets, scroll physics and system shortcuts; put personality in color, depth, motion, data presentation and the signature element.
- **macOS / desktop**: sidebar + list/table + detail, real toolbar and menu commands, keyboard shortcuts, right-click menus, multi-select, resizable windows (design for narrow and wide).
- **iOS / Android phones**: bottom navigation with 3–5 areas, primary actions in thumb reach, 44 pt / 48 dp minimum targets, sheets for quick creation, platform back behaviour (Android predictive back).
- **Tablets**: split views, pointer and keyboard support.

**Data-heavy apps (CRM, admin, trackers):** rows show the one field that drives action; status is never color alone (add a symbol or word); relative dates where recency matters; search, filters and saved views are first-class; empty/loading/error states everywhere; undo over confirmation where possible. Make the dense parts calm so the signature element can shine.

## 7. Calibration: what generated app UI looks like

These appear regardless of subject; don't spend free axes on them (if the brief asks for one, follow the brief):
1. Every row as an identical rounded card with the same grey shadow.
2. An icon in a colored circle at the start of every row, colors encoding nothing.
3. A blue→purple gradient header with a big number and small label on every screen.
4. Four identical stat tiles where a sorted list would answer the question.
5. Every element fading/sliding in on load; bounce on everything.
6. Glassmorphism on colorful blobs behind content.
7. Custom navigation that breaks platform gestures.
8. Hard-coded font sizes and hex colors scattered in views; no dark mode.
9. Emoji as icons; "Welcome back! 👋" headers.
10. Buttons that only change color on press, with no spring, no loading or success state.

## 8. Build (Pass 2)

- Tokens in one place (colors, spacing, radii, elevation, springs, durations); no literals in views.
- Reusable components for buttons (all states from §3), cards/sections, badges, empty states.
- Previews/stories with realistic data in light, dark, large text and the user's locale.
- Accessibility floor: large text without truncating key info, screen-reader labels for icon buttons, contrast in light/dark/high-contrast, full keyboard use on desktop, reduce-motion handled.
- Localization: allow ~30% text expansion. For Turkish: never uppercase UI strings manually (İ/ı), use locale-aware date, number and ₺ formatting.

## 9. Framework map

**SwiftUI** — `.spring(response:dampingFraction:)` or `.snappy`/`.smooth`/`.bouncy`; custom `ButtonStyle` reading `configuration.isPressed` for press scale; `.sensoryFeedback` for haptics; `matchedGeometryEffect` / `navigationTransition(.zoom)` for morphs; `contentTransition(.numericText())`, `symbolEffect`; `PhaseAnimator`/`KeyframeAnimator` for sequences; `MeshGradient`; `.glassEffect` for floating controls on the 26 releases; tokens in Asset Catalog + a `Theme` namespace.

**Flutter** — `AnimationController` + `SpringSimulation`, or implicit `Animated*` widgets; `GestureDetector` with `onTapDown/Up` for press scale; `HapticFeedback`; `Hero` and the `animations` package (`OpenContainer`, shared-axis) for morphs; `AnimatedSwitcher` for content changes; `flutter_animate` for sequences; Rive or Lottie for animated icons; tokens in `ThemeData` + `ThemeExtension`; adaptive Cupertino/Material per platform.

**Jetpack Compose** — `animate*AsState` with `spring()`; `interactionSource.collectIsPressedAsState()` for press scale; `LocalHapticFeedback`; `SharedTransitionLayout` for morphs; `AnimatedContent` for content changes; Material 3 expressive motion tokens; tokens in `MaterialTheme` + custom `CompositionLocal`s.

**React Native** — Reanimated (`withSpring`, shared values on the UI thread) + Gesture Handler; Pressable for press states; `expo-haptics`; Moti for declarative sequences; Skia for gradients/shaders; Lottie/Rive for animated icons.

**Tauri / Electron (web tech, desktop app)** — Motion (Framer Motion) or CSS springs via `linear()` easing; `:active` + spring release; View Transitions API for morphs; native-feeling window chrome, real menus and shortcuts; follow the frontend-design skill's typography and copy guidance.

## 10. Writing in the interface

- Name things in the user's words, not the data model's.
- Buttons say what happens ("Add Member", "Record Payment"), and the verb carries through the flow ("Archive" → "Archived").
- Errors say what happened and how to fix it, without apologizing. Empty states invite the first action.
- Follow platform casing (Title Case on macOS menus/buttons in English, ellipsis on commands needing more input: "Export…").

## 11. See the result: screenshots and motion review

Never sign off a design you haven't looked at. Pick the route by where the UI can run. Scripts are in `scripts/`, templates in `references/` (paths relative to this skill's folder).

| UI tech | Where it runs | How |
|---|---|---|
| HTML prototype, Tauri/Electron frontend, React Native Web, Flutter web build | Here (Playwright + Chrome) | `scripts/web_capture.py` |
| Flutter (any target) | Here if `flutter` is installed, otherwise the user's machine | `references/flutter_design_capture_test.dart` (golden PNGs, frame-by-frame press) |
| SwiftUI / AppKit / UIKit | Only on the user's Mac | `references/SwiftUISnapshots.swift` for components, `scripts/mac_capture.sh` for the running app and recordings |
| Jetpack Compose | JVM: Roborazzi/Paparazzi screenshot tests, or Compose Desktop | Write a screenshot test the same way as the Flutter template |
| Anything, as a fallback | A screen recording the user uploads | `scripts/contact_sheet.py --video` |

**Reaching the user's Mac:** if a device shell to the user's computer is available (the desktop app's connected folder), run builds, snapshot tests and `mac_capture.sh` there, then bring the PNG/MP4 into the workspace to read and to build contact sheets. If no connection exists, tell the user they can connect the project folder through the Claude desktop app, or ask them to run the command you give and attach the output (or simply a screen recording).

**Commands:**
```bash
# Web-rendered UI: stills + recorded interaction
python3 scripts/web_capture.py --url http://localhost:5173 --out cap --viewport 390x844 --scheme dark \
  --video --steps "wait:400; shot:rest; down:#save; wait:150; shot:pressed; up; wait:800; shot:done"

# Motion as one image (zoom on the control with --crop x,y,w,h in source pixels)
python3 scripts/contact_sheet.py --video cap/session.webm --fps 30 --start 0.8 --duration 1.0 --out press.png

# Flutter frames
flutter test --update-goldens test/design_capture_test.dart
python3 scripts/contact_sheet.py --frames 'test/goldens/press_*.png' --out press.png

# Apple platforms, on the Mac
scripts/mac_capture.sh ios-run -project App.xcodeproj App "iPhone 16 Pro"
scripts/mac_capture.sh ios-shot shot-dark.png dark
scripts/mac_capture.sh ios-rec press.mp4 4        # interact (or run an XCUITest) while recording
scripts/mac_capture.sh mac-run -project App.xcodeproj App && scripts/mac_capture.sh mac-rec App clip.mov 4
```
A recorded video includes page/app launch; first sheet the whole clip coarsely (`--fps 5`), find the interaction, then sheet that window at 30–60 fps.

**Review checklist** (read the PNGs/contact sheets, don't guess):
- Stills: hierarchy reads at a glance, one primary action, concentric corners, alignment, no clipped or truncated text at large text sizes, dark mode as deliberate as light, Turkish strings fit.
- Press: the first frame after touch-down already shows the press state (no lag).
- Release: a spring with a small overshoot, settling within ~300–450 ms; no jump or snap.
- Transitions: elements travel from where they came from (morphs connect), nothing pops in.
- Loading/success: the button keeps its footprint; no layout shift around it.
- Reduce motion: re-capture with `--reduced-motion` (web) or the system setting; feedback remains without movement.

Fix, re-capture, compare. Before handoff: remove one decoration, check every button has all its states.
