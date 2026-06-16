# HIFZU Mobile Design System

This document describes the visual design language used by the HIFZU
Flutter app (`mobile/`), introduced as a real `ThemeData`/tokens system in
place of the previous ad-hoc inline styling. It covers brand identity,
design tokens, the shared widget library, and how each screen uses them.

Two screens (**Home** and **Profile**) are documented here as **design-only
specs / mockups**. They are not implemented — the app currently ships with a
4-screen flow (Dashboard, Hafazan, Murajaah, Senarai Hafalan) reachable via
the router. The Home/Profile specs exist so a future pass can implement them
consistently with the rest of the system.

## 1. Brand identity

The palette is derived from the HIFZU logo ("hifzu — Memorize Better."):
a purple wordmark with a teal accent dot.

- **Primary**: a warm, friendly purple (`HifzuPalette.purple`) — used for
  primary actions, progress indicators, and the app's seed color.
- **Background**: a soft cream (`HifzuPalette.cream`) — warmer than pure
  white, used as the scaffold background.
- **Accent**: a saturated teal (`HifzuPalette.teal`), sampled from the dot
  above the wordmark. Used sparingly for highlights and "live" indicators,
  and reserved for the future Tarteel-mode "correct word" state.
- **Quran text**: rendered in **Amiri Quran**, a Uthmani-script Arabic
  typeface, so recitation text is always the most visually prominent element
  on Hafazan/Murajaah/Senarai Hafalan screens. All other UI text uses
  **Poppins**.

## 2. Color tokens (`lib/core/theme/hifzu_palette.dart`)

### Light theme (active)

| Token | Hex | Usage |
| --- | --- | --- |
| `purple` | `#7257D8` | Primary brand color, buttons, progress rings, FAB |
| `deepPurple` | `#49359A` | Outlined/text button foreground, hero card gradient end |
| `softPurple` | `#F1EDFF` | Progress ring track, neutral status pill background |
| `lavender` | `#E3DAFF` | Reserved accent surface |
| `cream` | `#FFFBF5` | Scaffold background |
| `ink` | `#2A2540` | Primary text color |
| `muted` | `#746F86` | Secondary/caption text |
| `mint` | `#BEEAD8` | Reserved accent surface |
| `teal` | `#21D6C0` | Accent highlight; reserved for Tarteel mode |
| `success` / `successSoft` | `#34A871` / `#E2F6EC` | "Memorized"/"Mastered" pills, success icon badges |
| `warning` / `warningSoft` | `#E8932E` / `#FCEEDB` | "Due today"/"Learning" pills, XP metric |
| `danger` / `dangerSoft` | `#D9536F` / `#FCE7EC` | "Overdue"/"Needs review" pills, streak metric |
| `surface` | `#FFFFFF` | Card background |
| `surfaceAlt` | `#F8F6FC` | Ayah preview container background |
| `border` | `#E7E0F7` | Card/input borders |

### Dark theme (tokens defined, not yet activated)

`HifzuPalette` also defines `darkBackground`, `darkSurface`,
`darkSurfaceAlt`, `darkBorder`, `darkInk`, `darkMuted`, and `darkPrimary`,
and `hifzuDarkTheme` (in `hifzu_theme.dart`) builds a complete dark
`ThemeData` from them. The app does not switch to it yet (`HifzuApp` always
uses `hifzuLightTheme`), but the dark theme is ready to enable once the team
wants to ship dark mode — no further design pass should be required for the
screens covered by this document.

### Reserved tokens

`tarteelStuck` (`#E4536C`) and `tarteelCorrect` (`#2FBE8F`) are reserved for
the future AI Recitation Tracking ("Tarteel mode") feature — a
word-by-word "stuck/mismatch" vs. "matched" highlight during live
recitation. No shipped screen uses them yet; they exist so that feature can
adopt the same palette without introducing new colors.

## 3. Typography (`lib/core/theme/hifzu_typography.dart`)

- **Base text theme**: `HifzuTypography.textTheme(base, color: ...)` applies
  Google Fonts **Poppins** to the Material text theme, with `ink` (light) /
  `darkInk` (dark) as the default text color.
- **`HifzuTypography.ayah({color, size = 28})`**: large Amiri Quran style
  for the primary recitation text on Hafazan/Murajaah session screens
  (line height 1.9, weight 400).
- **`HifzuTypography.ayahPreview({color})`**: smaller Amiri Quran style
  (20px, line height 1.8) for due-queue and Senarai Hafalan preview
  snippets.
- **`HifzuTypography.eyebrow`**: 12px, weight 700, letter-spacing 0.4,
  `muted` color — used for small all-caps-style labels (e.g. the Arabic
  surah name above an ayah preview).

## 4. Spacing & radius (`lib/core/theme/hifzu_spacing.dart`)

A 4px grid drives all padding, gaps, and corner radii on restyled screens:

| Token | Value |
| --- | --- |
| `HifzuSpacing.xs` | 4 |
| `HifzuSpacing.sm` | 8 |
| `HifzuSpacing.md` | 12 |
| `HifzuSpacing.lg` | 16 |
| `HifzuSpacing.xl` | 20 |
| `HifzuSpacing.xxl` | 24 |
| `HifzuSpacing.xxxl` | 32 |

| Token | Value | Usage |
| --- | --- | --- |
| `HifzuRadii.sm` | 12 | Small icon containers (metric badges) |
| `HifzuRadii.md` | 16 | Ayah preview containers, hero icon badge |
| `HifzuRadii.lg` | 20 | `HifzuCard`, app `CardTheme` |
| `HifzuRadii.xl` | 28 | `HifzuHeroCard` |
| `HifzuRadii.pill` | 999 | Status pills, progress bars |

## 5. Theme (`lib/core/theme/hifzu_theme.dart`)

`hifzuLightTheme` (active) and `hifzuDarkTheme` (ready, not wired) configure:

- `ColorScheme.fromSeed` seeded from `purple` (light) / `darkPrimary` (dark).
- `CardThemeData`: flat (`elevation: 0`), `HifzuRadii.lg` rounded, bordered —
  shared by Material `Card` and `HifzuCard`.
- `InputDecorationTheme`: filled fields on `surfaceAlt`, `HifzuRadii.md + 2`
  rounded, purple 2px focus border.
- `FilledButtonThemeData`: purple background, full-width (`Size.fromHeight(56)`),
  `HifzuRadii.md + 2` rounded, bold 16px label.
- `OutlinedButtonThemeData` / `TextButtonThemeData`: `deepPurple` foreground,
  bordered, bold label.
- `FloatingActionButtonThemeData`: purple background, white foreground.

## 6. Shared widget library (`lib/core/widgets/`)

### `HifzuCard` / `HifzuHeroCard`

- **`HifzuCard`**: the default content surface — white, `HifzuRadii.lg`
  rounded, bordered, soft drop shadow. Optional `onTap` wraps it in an
  `InkWell`. Used for ayah cards, due-queue tiles, Senarai Hafalan tiles,
  and dashboard metric tiles.
- **`HifzuHeroCard`**: a bold purple→deepPurple gradient variant,
  `HifzuRadii.xl` rounded, white default text color. Used for the
  Dashboard's streak hero banner.

### `HifzuProgressRing`

A circular progress indicator (0–100) with a percentage (or custom) label
centered inside it. Defaults to purple-on-softPurple. Used for retention
scores on Murajaah due-queue tiles and Senarai Hafalan entries.

### `HifzuStatusPill` / `HifzuPillTone`

A small rounded label with an optional leading icon. `HifzuPillTone` maps to
color pairs:

| Tone | Background | Foreground | Example labels |
| --- | --- | --- | --- |
| `neutral` | `softPurple` | `deepPurple` | (default/unused currently) |
| `success` | `successSoft` | `success` | "Memorized", "Mastered" |
| `warning` | `warningSoft` | `warning` | "Due today", "Learning" |
| `danger` | `dangerSoft` | `danger` | "Overdue", "Needs review" |

### `HifzuEmptyState`

A centered icon badge (purple-on-softPurple circle) + bold title + optional
muted message. Used whenever a list/queue has zero items, so the screen
reads as "nothing to do" rather than "broken" or "still loading". Used on
Murajaah (no ayahs due) and Senarai Hafalan (no memorized ayahs yet).

### `HifzuResultStat`

Renders a bold stat value plus a muted unit/label as a single
`Text.rich`/`TextSpan` pair (so the combined plain text, e.g. `"+5 XP"`,
still matches `find.text(...)` in widget tests while the two halves are
styled differently). Extracted from the Murajaah session result screen and
shared with the Hafazan session result screen — both render a row of three:
recall %, repetition count, and XP earned.

## 7. Screen specs (implemented)

### Dashboard (`features/dashboard/presentation/pages/dashboard_page.dart`)

- AppBar: "Dashboard".
- `HifzuHeroCard` showing the current streak (`Icons.local_fire_department_rounded`
  in a translucent white badge, "`{n} day streak`" + "Keep it going today!").
- A row of two `HifzuCard` metric tiles: **XP** (warning palette,
  `Icons.bolt_rounded`) and **Streak** (danger palette,
  `Icons.local_fire_department_rounded`).
- A full-width **Mastered** metric tile (success palette,
  `Icons.menu_book_rounded`), showing `summary.masteredAyahs` — sourced from
  the backend's `memorization.mastered_ayahs`, which counts
  `memorization_bank` rows with `memorization_status = 'mastered'`.

### Hafazan session (`features/hafazan/presentation/pages/hafazan_page.dart`)

- AppBar: "Hafazan", with a close button that opens the "Leave this
  session?" confirmation dialog.
- A `HifzuRadii.pill`-rounded `LinearProgressIndicator` (purple-on-softPurple)
  showing progress through the session's ayahs, with a muted
  `"{mission title} · {index}/{total}"` caption beneath it.
- The ayah itself is shown inside a `HifzuCard` that fills the remaining
  space: `HifzuTypography.ayah()` for the Arabic text (or a muted
  "Recite from memory" placeholder when hidden), with the translation below
  in muted style when text is visible.
- A "Listen" / "Hide Text"/"Show Text" button row (outlined buttons), then a
  "Repeat · {n}" outlined button.
- A "How was the recall?" prompt with "Needs work" (outlined) / "I recalled
  it" (filled) buttons.
- A primary "Next Ayah" / "Complete Session" filled button, enabled once a
  recall choice has been made for the current ayah.
- **Result view**: a success icon badge (`successSoft` circle,
  `Icons.check_circle_rounded` in `success`), "Session complete" headline,
  a `HifzuCard` row of three `HifzuResultStat`s (recall %, repetitions, XP),
  and a "Done" filled button that returns to the missions list.

### Murajaah due queue (`features/murajaah/presentation/pages/murajaah_page.dart`)

- AppBar: "Murajaah", with a "Senarai Hafalan" icon button
  (`Icons.menu_book_outlined`) navigating to `/senarai-hafalan`.
- Empty state: `HifzuEmptyState` with `Icons.celebration_rounded`,
  "No ayahs are due for revision today." / "Come back tomorrow for your next
  Murajaah."
- Non-empty: a list of `HifzuCard` tiles, each showing surah name + ayah
  number, a `HifzuStatusPill` ("Overdue" in danger / "Due today" in warning),
  an optional `HifzuProgressRing` for the retention score, and an
  `surfaceAlt`-backed ayah preview block (Arabic surah name via
  `HifzuTypography.eyebrow`, ayah text via `HifzuTypography.ayahPreview()`,
  both right-aligned/RTL).
- A "Start Review" extended FAB, disabled when the due queue is empty.

### Murajaah session (`features/murajaah/presentation/pages/murajaah_session_page.dart`)

Same layout pattern as the Hafazan session screen (progress bar, `HifzuCard`
ayah display, Hide/Show Text, Repeat, recall buttons, Next/Complete Review),
with a "Review complete" result view using the same `HifzuResultStat` row.

### Senarai Hafalan (`features/bank_hafazan/presentation/pages/bank_hafazan_page.dart`)

- AppBar: "Senarai Hafalan", with a close button back to Murajaah.
- Empty state: `HifzuEmptyState` with `Icons.menu_book_outlined`, "No
  memorized ayahs yet." / "Complete a Hafazan session to add ayahs to your
  Senarai Hafalan."
- Non-empty: a list of `HifzuCard` tiles per `memorization_bank` entry —
  surah name + ayah number, a `HifzuStatusPill` mapped from
  `memorization_status`:
  - `mastered` → "Mastered" (success, `Icons.star_rounded`)
  - `memorized` → "Memorized" (success, `Icons.check_circle_rounded`)
  - `weak` → "Needs review" (danger, `Icons.priority_high_rounded`)
  - anything else → "Learning" (warning, `Icons.school_rounded`)

  plus an optional `HifzuProgressRing` for the retention score, the same
  `surfaceAlt` ayah preview block as the Murajaah due-queue tile, and a muted
  footer line describing the next Murajaah date ("Due for Murajaah today" /
  "Next Murajaah: tomorrow" / "Next Murajaah: in N days" /
  "Not yet scheduled for Murajaah").

## 8. Screen specs (design-only — not implemented)

The following two screens are **specs/mockups only**. They describe how a
future Home and Profile screen should look using the tokens and widgets
above, consistent with the implemented screens. Implementing them is
out of scope for this redesign pass.

### Home (spec)

A landing screen combining elements of Dashboard with quick links:

- AppBar: "HIFZU" wordmark, with the active child's name/avatar.
- `HifzuHeroCard` "today's progress" summary (streak + today's XP), matching
  the Dashboard hero.
- A 2-up row of `HifzuCard` quick-action tiles: "Continue Mission" (purple
  icon badge, `Icons.menu_book_rounded`) and "Murajaah due" (warning/danger
  icon badge depending on whether anything is overdue,
  `Icons.replay_rounded`), each navigating to the corresponding flow.
- A "Recently memorized" horizontal list of compact `HifzuCard` tiles
  (surah + ayah, `HifzuTypography.ayahPreview()`), each linking into Senarai
  Hafalan — reusing the same tile content as that screen at a smaller scale.

### Profile (spec)

- AppBar: "Profile".
- A `HifzuHeroCard` header with the user's avatar/initials, name, and role
  (Parent/Child).
- A `HifzuCard` list of account rows (child selector, notification
  preferences, app appearance/theme — wiring up `hifzuDarkTheme` would live
  here, sign out), each row using `HifzuTypography.eyebrow` for a section
  label and `ink`/`muted` text for the row title/subtitle, with a trailing
  chevron icon.
- Destructive actions (e.g. "Sign out") styled with `HifzuPalette.danger` on
  an `OutlinedButton`.

## 9. States

- **Loading**: `AsyncValueView` shows a centered `CircularProgressIndicator`
  (purple, via the app's `ColorScheme`).
- **Error**: `AsyncValueView` shows a centered message with a "Retry" action
  that calls `ref.invalidate(...)` on the relevant provider.
- **Empty**: `HifzuEmptyState` (see §6) — used on Murajaah and Senarai
  Hafalan.

## 10. Accessibility

- All interactive controls use Material's default minimum tap target sizes
  (`OutlinedButton`/`FilledButton`/`TextButton` themes set
  `minimumSize: Size(48, 48)` or larger).
- Text color pairs (`ink`/`muted` on `cream`/`surface`/`surfaceAlt`, and the
  status-pill foreground/background pairs) were chosen for sufficient
  contrast against their backgrounds.
- Arabic ayah text is always given `textDirection: TextDirection.rtl` and
  right-aligned, independent of the device locale.
- `HifzuProgressRing` and status pills always pair color with an icon and/or
  text label, so status is never conveyed by color alone.

## 11. Future-proofing: Tarteel mode

The `tarteelStuck`/`tarteelCorrect` palette tokens and the dark theme
(`hifzuDarkTheme`) are deliberately defined now so that the planned AI
Recitation Tracking ("Tarteel mode") feature and a future dark-mode toggle
can be built directly on this token set, without a follow-up visual design
pass.
