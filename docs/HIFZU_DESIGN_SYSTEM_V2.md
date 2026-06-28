# HIFZU Design System V2

> **Status**: Canonical. All new screens must follow this document.  
> **Supersedes**: `docs/HIFZU_DESIGN_SYSTEM.md` (V1 reference only)  
> **Flutter tokens**: `mobile/lib/core/theme/`

---

## 1. Brand Principles

Five non-negotiable design principles drive every decision in HIFZU.

### 1.1 Sacred Hierarchy
Quran text is the typographic hero of every session screen. No other content competes with it visually. The moment an ayah appears, the eye must go there first. This means:
- Ayah text is always the largest, highest-contrast element when reciting
- No gradient, image, or pattern sits behind Quran text — white, cream, or surfaceAlt only
- XP, progress rings, and navigation never overlap Quran content

### 1.2 Premium Restraint
HIFZU is a premium educational product, not a gamified toy. Visual richness comes from space, type weight, and subtle tonal surfaces — not from decoration, emojis, or confetti. Every ornament must earn its place by serving the memorisation journey.

### 1.3 Trust Architecture
Two audiences share every session screen: children who memorise and parents who supervise. The interface must signal safety and seriousness to parents (clean, no dark patterns, legible at 50+ cm) while remaining encouraging and clear for children (generous tap targets, positive language, no punishing red).

### 1.4 Islamic Minimalism
Traditional Islamic art achieves depth through repeating geometry and negative space — not through maximalism. HIFZU inherits this grammar: grid-based layouts, geometric border treatments, generous breathing room. Cultural cues are present but restrained.

### 1.5 Breath
The app should feel like turning pages of a Mushaf — deliberate, unhurried, reverent. Long loading states are replaced with informative skeletons. Transitions are unhurried. Empty states are warm, not clinical.

---

## 2. Color System

**Source file**: `mobile/lib/core/theme/hifzu_palette.dart`

### 2.1 Brand Core

| Token | Hex | Role |
|---|---|---|
| `purple` | `#6C4CF1` | Primary brand — CTA buttons, progress rings, active nav |
| `deepPurple` | `#4A36D8` | Darker variant — heading accents, outlined button text |
| `softPurple` | `#F4F1FF` | Lightest brand — pill backgrounds, selected state fill |
| `lavender` | `#E4DBFF` | Mid-tone — dividers, tinted card accents |
| `cream` | `#FAF8F5` | Scaffold background — warm parchment feel |
| `ink` | `#241F4B` | Primary text — all UI prose |
| `muted` | `#7E7897` | Secondary text — metadata, captions, empty state copy |
| `teal` | `#2DD4BF` | Accent — recording indicator, Tarteel mode only |

### 2.2 Surface Hierarchy (Light)

Five levels. Each level reads as slightly more "on top" than the one below.

```
Level 0  cream       #FAF8F5   Scaffold background
Level 1  surfaceAlt  #F8F6FC   Input fills, alt containers, contextCards
Level 2  surface     #FFFFFF   Cards, sheets, dialogs
Level 3  lavender    #E4DBFF   Tinted accent surfaces, selection rings
Level 4  softPurple  #F4F1FF   Pill backgrounds, nav indicator
```

### 2.3 Semantic Tokens

| Token | Hex | When to use |
|---|---|---|
| `success` / `successSoft` | `#22C55E` / `#DCFCE7` | Memorised, correct recall, session complete |
| `warning` / `warningSoft` | `#F59E0B` / `#FEF3C7` | Needs review, 50–74% score, partial recall |
| `danger` / `dangerSoft` | `#EF4444` / `#FEE2E2` | Error states, destructive actions only |
| `info` / `infoSoft` | `#3B82F6` / `#EFF6FF` | System notes, non-critical guidance |

**Critical rule**: Never use `danger` to indicate "wrong pronunciation" or "incorrect recall." Red distresses children. Use `warning` (amber) for "needs improvement" and `muted` for neutral feedback.

### 2.4 Achievement Tokens

| Token | Hex | When to use |
|---|---|---|
| `gold` | `#D97706` | XP counter text, streak fire icon, achievement badge text |
| `goldBright` | `#F59E0B` | Star icons, badge borders |
| `goldSoft` | `#FEF3C7` | Achievement card background |

Gold is exclusively for positive reinforcement moments — XP earned, streaks, badges. Never use gold for navigation or status.

### 2.5 Elevation Shadow System

Defined as `List<BoxShadow>` constants in `HifzuPalette`.

| Constant | Usage |
|---|---|
| `shadowCard` | `HifzuCard` — ambient `0x0A` opacity, 18px blur |
| `shadowHero` | `HifzuHeroCard` — deeper purple tint, 24px blur |
| `shadowSheet` | Bottom sheets — upward shadow catch-light |
| `shadowDialog` | Dialogs — deeper ambient shadow |

### 2.6 Dark Theme Tokens

Defined but not activated. Enable with `ThemeMode.system` and `hifzuDarkTheme` in `MaterialApp`. All dark tokens prefixed `dark` in `HifzuPalette`.

### 2.7 Reserved Tokens

`tarteelStuck`, `tarteelCorrect`, `tarteelPending` — reserved for Phase 3 real-time word-tracking (Tarteel mode). No current screen uses them.

---

## 3. Typography

**Source file**: `mobile/lib/core/theme/hifzu_typography.dart`

### 3.1 Typeface Strategy

**UI Font — Poppins (Google Fonts)**
- Applies to all Latin interface text via `HifzuTypography.textTheme()`
- Geometric round forms echo the HIFZU logo letterforms
- Never used for Quran verse content

**Quran Font — Amiri Quran (Google Fonts)**
- Uthmani Mushaf script; correct contextual Arabic letterforms; accurate harakāt placement
- Used exclusively via `QuranText` widget or `HifzuTypography.ayah*` styles
- Never used for transliteration, UI labels, or surah-number badges
- Line height always ≥ 2.0 to leave breathing room between harakāt

**Fallback chain**: Amiri → Scheherazade New → Noto Naskh Arabic → Arial → serif

### 3.2 Quran Text Scale

| Style | Size | Line Height | Used for |
|---|---|---|---|
| `ayah()` | 30px | 2.05 | Primary recitation — Hafazan, Murajaah session |
| `ayahPreview()` | 23px | 2.0 | Due-queue rows, SemakBacaan contextCard, bank list |
| `surahTitle()` | 22px | 1.4 | Surah Arabic name in AppBar, compact header |
| `ayahInline()` | 18px | 1.5 | Basmala in surah detail, short embedded phrases |

### 3.3 UI Text Scale

| Style constant | Size | Weight | Line Height | Use case |
|---|---|---|---|---|
| `displayHero` | 56px | 800 | 1.0 | Session result hero number, one per screen maximum |
| `displayMetric` | 40px | 800 | 1.1 | Score %, XP total in result cards |
| `headlineLarge` | 28px | 800 | 1.2 | Page titles, onboarding headings |
| `headlineMedium` | 24px | 800 | 1.25 | Section headings, dialog titles |
| `titleLarge` | 20px | 800 | 1.3 | AppBar title, sheet title, card section title |
| `titleMedium` | 17px | 700 | 1.35 | Card primary line, list tile title |
| `titleSmall` | 15px | 700 | 1.4 | Button labels, tab labels |
| `bodyLarge` | 16px | 400 | 1.6 | Primary reading paragraphs |
| `bodyMedium` | 14px | 400 | 1.55 | Default body — list subtitles, modal text |
| `bodySmall` | 13px | 400 | 1.5 | Supporting detail, helper text (muted color) |
| `labelLarge` | 13px | 700 | 1.3 | Status pills, section count badges |
| `labelMedium` | 12px | 600 | 1.3 | Divider labels, metadata, input labels (muted) |
| `eyebrow` | 12px | 700 | — | Section eyebrows, stat labels (ls 0.4) |
| `caption` | 11px | 400 | 1.4 | Timestamps, fine print (muted) |
| `navLabel` | 11px | 600 | 1 | Navigation tab (inactive) |
| `navLabelSelected` | 11px | 700 | 1 | Navigation tab (active) |

### 3.4 Typography Rules

1. A screen may use at most **two Quran text sizes** (e.g. ayah + surahTitle)
2. **Letter spacing** is negative for Display/Headline (tighter at large sizes), zero for Body
3. **Never bold Quran text** — `FontWeight.w400` is canonical; weight is embedded in the typeface forms
4. **Font preload**: call `HifzuTypography.preload()` at app startup to avoid FOUT on first Quran screen

---

## 4. Spacing Scale

**Source file**: `mobile/lib/core/theme/hifzu_spacing.dart`

### 4.1 Base Grid

8px base unit. Every spacing value is a multiple of 4.

| Token | Value | Primary use |
|---|---|---|
| `xs` | 4px | Icon gap, tight inline spacing |
| `sm` | 8px | Between list items, pill internal padding |
| `md` | 12px | Card internal gap, between label + field |
| `lg` | 16px | Card padding (default), section gap |
| `xl` | 20px | Page horizontal padding, hero card padding |
| `xxl` | 24px | Bottom sheet top padding, result section gap |
| `xxxl` | 32px | Full-page section breathing room |

### 4.2 Application Rules

- **Page horizontal padding**: `xl` (20px) on both sides — matches iOS content margin convention
- **Card padding**: `lg` (16px) default, `xl` (20px) for hero/action cards
- **Between cards in a list**: `sm` (8px) vertical gap
- **Between sections on a page**: `xxxl` (32px) or more
- **AppBar bottom to content**: `md` (12px)

---

## 5. Border Radius

**Source file**: `mobile/lib/core/theme/hifzu_spacing.dart` (`HifzuRadii`)

| Token | Value | Used for |
|---|---|---|
| `sm` | 12px | Error tiles, sub-card containers, chip elements |
| `md` | 16px | Navigation bar indicator, icon badge containers |
| `lg` | 20px | Buttons (all variants) — primary interactive radius |
| `xl` | 24px | Cards (`HifzuCard`, `HifzuHeroCard`) |
| `xxl` | 28px | Bottom sheets, dialogs, bottom nav pill |
| `pill` | 999px | Status pills, tag badges, avatar rings |

### 5.1 Rules

- **Never** use free-hand radius values (e.g. `BorderRadius.circular(10)`) — always use `HifzuRadii`
- Buttons always use `lg` (20px), even when appearing inside cards
- Modal surfaces (sheets, dialogs) always use `xxl` (28px) on the open edge
- Interactive surfaces (tappable cards) use the same radius as their container

---

## 6. Elevation

HIFZU does not use Material drop shadows arbitrarily. Shadow signals genuine layer separation.

| Level | Token(s) | Visual | Used for |
|---|---|---|---|
| 0 | (none) | Flat | Cards directly on `cream` background |
| 1 | `shadowCard` | Subtle ambient | `HifzuCard` — standard content cards |
| 2 | `shadowHero` | Purple-tinted, deeper | `HifzuHeroCard` — gradient hero areas |
| 3 | `shadowSheet` | Upward edge light | Bottom sheets modal catch-light |
| 3 | `shadowDialog` | Full ambient | Alert dialogs, date pickers |

**Rule**: No `elevation` on buttons — flat is correct. Elevation only signals separate layers, not interactivity.

---

## 7. Motion System

**Source file**: `mobile/lib/core/theme/hifzu_motion.dart`

### 7.1 Duration Tokens

| Token | Value | Used for |
|---|---|---|
| `instant` | 80ms | State flicker — checkbox, icon swap |
| `micro` | 150ms | Button press ripple, chip select |
| `quick` | 200ms | Tab switch, inline expand/collapse |
| `standard` | 300ms | Cross-screen cards, animated containers |
| `gentle` | 400ms | Bottom sheet reveal, result card appear |
| `reverent` | 550ms | Ayah text fade-in, hero section entrance |
| `ceremony` | 700ms | Session start, full-page completion moment |

### 7.2 Easing Tokens

| Token | Curve | When |
|---|---|---|
| `standardEasing` | `easeInOut` | Elements repositioning within screen |
| `enter` | `easeOutCubic` | Elements arriving from off-screen |
| `exit` | `easeInCubic` | Elements leaving the screen |
| `emphasised` | `easeOutExpo` | High-attention reveals — score, XP |
| `spring` | `elasticOut` | Reward moments — star burst, badge pop |
| `linear` | `linear` | Progress bars, timers |

### 7.3 Animation Principles

**Sacred entrance**: Quran ayah text always fades in (`reverent` / 550ms, `enter` curve). It does not slide. The text materialises — as if appearing on the page.

**UI immediacy**: Navigation, button states, and tab switches use `quick` (200ms) or faster. The interface never makes users wait for their own interactions.

**Completion ceremony**: Session complete screens use `gentle`–`ceremony` durations with `emphasised` easing. The result should feel like a reward being unwrapped, not a data update.

**No gratuitous animation**: Every animation must have a reason. If removing it doesn't reduce clarity or feedback, remove it.

### 7.4 Key Animation Recipes

**Pulse (Recording indicator)**
```dart
// Controller: 900ms, repeat(reverse: true)
// Opacity tween: 0.45 → 1.0, Curves.easeInOut
// Start in _startRecordingFlow(), stop in _stopAndCheck()
// NEVER call repeat() in initState() — breaks pumpAndSettle in tests
```

**AnimatedSwitcher (Ayah text/hint swap)**
```dart
// duration: HifzuMotion.switcherDuration (180ms)
// Use ValueKey on child to trigger transition
```

**Page transitions**: Use `HifzuPageTransitionBuilder` — 4% horizontal slide + fade, `standard` duration, `enter`/`exit` curves.

---

## 8. Icon Style

### 8.1 Specification

- **Style**: Material Symbols — **Rounded** variant exclusively
- Reason: Rounded corner matches `HifzuRadii.xl` card radius, creating visual harmony
- **Never** use Outlined or Sharp variants
- Third-party icon packs (FontAwesome etc.) are not permitted

### 8.2 Size Scale

| Use case | Size |
|---|---|
| Inline text icon | 16px |
| List tile leading | 20px |
| Navigation bar | 22px |
| Action button (icon-only) | 24px |
| Card accent | 26px |
| Empty state badge | 26px |
| Recording indicator | 28px |
| Hero moment icon | 52px |

### 8.3 Color Rules

- Icons inherit `HifzuPalette.ink` by default in `IconTheme`
- Navigation: `deepPurple` (selected), `muted` (inactive)
- Semantic: match the semantic color (`success`, `warning`, `danger`)
- On colored backgrounds (hero card): `Colors.white`
- Never use a custom icon color that is not a `HifzuPalette` token

### 8.4 Naming Convention

All icon references in code use the `_rounded` suffix:
```dart
Icons.mic_rounded          // ✓
Icons.mic                  // ✗
Icons.mic_outlined         // ✗
```

---

## 9. Islamic Visual Language

### 9.1 Philosophy

HIFZU's Islamic aesthetic is expressed through **structure and restraint**, not literal ornamentation. The visual language borrows from classical Islamic geometry (8-fold and 6-fold symmetry, interlocking forms) but translates it into modern spacing and border patterns — never clipart or stock mosque imagery.

### 9.2 Quran Text as Sacred Object

Rules for displaying Quran content:
- **Always right-aligned** (`textDirection: TextDirection.rtl`)
- **Never truncated with ellipsis** in primary session views — use overflow: clip only in compact previews with `maxLines`
- **Never on color** — Quran text background must be surface (white), cream, or surfaceAlt
- **Never editable** — Quran text is always read-only display
- **Basmala treatment**: Al-Fatiha (Surah 1) and all surahs except At-Tawba (Surah 9) display the Basmala above their first ayah as a `_BasmalaCard`

### 9.3 Directional Considerations

Arabic flows right-to-left. Quran text uses `textDirection: TextDirection.rtl` explicitly. UI elements adjacent to Quran text should visually flow right-to-left in their alignment.

When mixing Arabic and Latin in one view:
- Arabic (Quran) content is always `textAlign: TextAlign.right`
- Latin UI labels can be left-aligned; they do not need to mirror
- Never set `textDirection: rtl` on Latin UI elements

### 9.4 Color in Islamic Context

Islamic tradition associates specific colors with spiritual meaning:
- **Green** (`#22C55E` — our `success`): life, growth, paradise — appropriate for correct recall, completed memorisation
- **White/Cream**: purity, clarity — our primary reading surfaces
- **Purple** (our brand): royalty, wisdom — appropriate for a learning product
- **Gold** (our achievement): value, blessing — used for XP/achievements only
- **Red** (`danger`): use only for system errors, never for religious feedback

### 9.5 Geometric Pattern Usage (Future)

Reserved for: session completion backgrounds, onboarding decorative panels.
Rules when implemented:
- Pattern opacity: 4–8% maximum over surface backgrounds
- Pattern color: `lavender` or `softPurple` only
- Never behind Quran text
- Never animated (patterns are still, content moves)

---

## 10. Card System

**Source file**: `mobile/lib/core/widgets/hifzu_card.dart`

### 10.1 Card Variants

**`HifzuCard`** — Standard content card
```dart
HifzuCard(child: ..., padding: ..., color: ..., onTap: ...)
// Default: white background, shadowCard elevation, xl (24px) radius, border
// color: override surface for semantic states (softPurple, surfaceAlt, etc.)
// onTap: wraps in InkWell with matching radius
```

**`HifzuHeroCard`** — Gradient hero card
```dart
HifzuHeroCard(child: ..., padding: ...)
// Purple → deepPurple gradient, white text by default, shadowHero
// Used for: today's progress summary, mission overview header
```

**Planned: `HifzuAyahCard`** — Full-width ayah display card
- Cream background (`HifzuPalette.cream`)
- Generous vertical padding (`xl` top + bottom)
- Single ayah text centered, no border

**Planned: `HifzuStatCard`** — Metric tile
- White surface, bordered
- Number + label stacked vertically
- Tap → optional drill-down

**Planned: `HifzuAlertCard`** — Semantic status inline message
- Color driven by `HifzuPillTone`
- Left accent border (3px)
- Icon + title + optional body text

### 10.2 Card Composition Rules

- Cards do not nest beyond two levels deep (card inside a card is the maximum)
- `padding` inside cards: default `lg` (16px); increase to `xl` (20px) for hero content
- Cards always use `border: Border.all(color: HifzuPalette.border)` — no borderless floating cards
- Tappable cards: always provide a `tooltip` if the action isn't self-evident

---

## 11. Button System

Defined in `hifzu_theme.dart`. Three interaction tiers.

### 11.1 Tier 1 — Primary: `FilledButton`

```dart
FilledButton(onPressed: ..., child: Text('Label'))
FilledButton.icon(onPressed: ..., icon: Icon(...), label: Text('Label'))
```

- Background: `purple` (disabled: `softPurple`)
- Text: white (disabled: `muted`)
- Height: 52px minimum (full-width by default via `Size.fromHeight`)
- Radius: `lg` (20px)
- Used for: the one most-important action per page

**Rules**:
- Maximum one `FilledButton` per screen state
- Always full-width unless in a constrained row (e.g. dialog actions)
- No elevation on FilledButton

### 11.2 Tier 2 — Secondary: `OutlinedButton`

```dart
OutlinedButton(onPressed: ..., child: Text('Label'))
OutlinedButton.icon(onPressed: ..., icon: Icon(...), label: Text('Label'))
```

- Border: `border` color (1px)
- Text/icon: `deepPurple`
- Height: 48px minimum
- Radius: `lg` (20px)
- Used for: secondary CTAs, alternative paths, "Semak Bacaan" type actions

**Rules**:
- Multiple `OutlinedButton`s allowed per screen
- When paired with `FilledButton` in a row, give equal `Expanded` width

### 11.3 Tier 3 — Ghost: `TextButton`

```dart
TextButton(onPressed: ..., child: Text('Label'))
```

- Color: `deepPurple`
- Weight: 800
- Used for: "Teruskan sesi" (low-weight path), destructive-confirm cancel action

**Variant — Destructive Ghost**:
```dart
TextButton(
  style: TextButton.styleFrom(foregroundColor: HifzuPalette.danger),
  onPressed: ...,
  child: Text('Padam'),
)
```

### 11.4 Button Size Variants

**Standard** (default): height 52px (Filled), 48px (Outlined/Text)  
**Compact**: `minimumSize: Size(48, 36)` — used inside cards, result rows, action chips  
**Icon-only**: `IconButton` — 44×44 minimum tap area, always provide `tooltip`

### 11.5 Button Rules

- A button row with more than 2 buttons signals a design problem — reconsider IA
- Never put 3 `FilledButton`s on one screen state
- Disabled state: use `null` `onPressed`, never `Colors.grey` workaround
- Loading state: replace label with `SizedBox.square(dimension:18, child: CircularProgressIndicator(strokeWidth:2, color:Colors.white))`

---

## 12. Input System

### 12.1 Standard Text Field

Theme applied globally via `inputDecorationTheme` in `hifzu_theme.dart`.

```dart
TextFormField(
  decoration: InputDecoration(
    labelText: 'Ayat permulaan',
    hintText: '1',
  ),
  validator: (v) => v == null || v.isEmpty ? 'Wajib diisi.' : null,
)
```

States:
- **Default**: `surfaceAlt` fill, `border` 1px outline
- **Focused**: `purple` 2px border
- **Error**: `danger` 1px border (2px when focused), `danger` helper text below
- **Disabled**: `surfaceAlt` fill, `border` border, `muted` text

### 12.2 Dropdown Field

```dart
DropdownButtonFormField<T>(
  decoration: const InputDecoration(labelText: 'Pilih surah'),
  items: ...,
  onChanged: ...,
)
```

Same theme as text field. `DropdownButtonFormField` inherits `inputDecorationTheme` automatically.

### 12.3 Error Copy Rules

Error messages in Malay (all UI copy is Malay):
- Always end with a period
- Describe the constraint, not the failure: "Ayat melebihi had." not "Invalid!"
- Max one sentence
- Never blame the user: "Pilih surah dahulu." not "You didn't choose a surah"

### 12.4 Input Validation Timing

- Validate on submit (not on every keystroke) for text fields
- Show inline error immediately on field blur only for destructive mismatches (end < start range)
- Never auto-correct Quran transliteration or Arabic text — respect religious content

---

## 13. Dialogs

### 13.1 Alert Dialog

```dart
showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
    title: const Text('Keluar daripada sesi?'),
    content: const Text('Kemajuan sesi ini akan disimpan.'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(ctx, false),
        child: const Text('Teruskan sesi'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(ctx, true),
        child: const Text('Keluar'),
      ),
    ],
  ),
)
```

Shape: `xxl` (28px) radius — from `dialogTheme`  
Background: white surface  
Shadow: `shadowDialog`

**Rules**:
- Maximum 2 actions
- Cancel/dismiss action always uses `TextButton` (left/first)
- Confirm/destructive action always uses `FilledButton` (right/second)
- For destructive confirms: `FilledButton.styleFrom(backgroundColor: HifzuPalette.danger)`
- Dialog title: `titleLarge` weight (800), max 6 words
- Dialog content: `bodyMedium`, max 2 sentences
- Never use dialogs for forms longer than 2 fields — use a bottom sheet instead

### 13.2 Confirmation Pattern for Session Navigation

The session back-navigation guard (`PopScope`) pattern is canonical for any screen with in-progress state:

```dart
PopScope(
  canPop: false,
  onPopInvokedWithResult: (didPop, _) { if (!didPop) _confirmExit(); },
  child: Scaffold(...)
)
```

AppBar leading: `IconButton(icon: Icon(Icons.close), tooltip: 'Keluar', onPressed: _confirmExit)`

---

## 14. Bottom Sheets

### 14.1 Standard Sheet

All modal bottom sheets use `showModalBottomSheet` with `isScrollControlled: true` and `useSafeArea: true`:

```dart
showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => SemakBacaanSheet(...),
)
```

Interior structure:
```
Padding(
  padding: EdgeInsets.only(
    left:   HifzuSpacing.lg,   // 16px
    right:  HifzuSpacing.lg,
    top:    HifzuSpacing.lg,
    bottom: MediaQuery.viewInsetsOf(context).bottom + HifzuSpacing.lg,
  ),
  child: SingleChildScrollView(
    child: Column(mainAxisSize: MainAxisSize.min, ...)
  ),
)
```

**Sheet title row** — always use this pattern:
```dart
Row(children: [
  Expanded(child: Text(title, style: HifzuTypography.titleLarge)),
  IconButton(tooltip: 'Tutup', onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded)),
])
```

### 14.2 Sheet Drag Handle

Not shown by default (`showDragHandle: false`). Use a thin pill indicator if the sheet is dismissible by drag:
```dart
Container(
  width: 38, height: 4,
  decoration: BoxDecoration(color: HifzuPalette.border, borderRadius: BorderRadius.circular(HifzuRadii.pill)),
)
```

### 14.3 Rules

- Bottom sheets for forms: always handle keyboard insets via `viewInsetsOf`
- Use `SingleChildScrollView` inside sheets — never assume content fits without scroll
- Never put a second modal sheet above an existing sheet (replace, don't stack)
- Sheet title text style: `titleLarge` (20px w800)

---

## 15. Progress Indicators

### 15.1 Session Progress Bar

Used in Hafazan and Murajaah session screens.

```dart
ClipRRect(
  borderRadius: BorderRadius.circular(HifzuRadii.pill),
  child: LinearProgressIndicator(
    value: (currentIndex + 1) / total,
    minHeight: 8,
    backgroundColor: HifzuPalette.softPurple,
    valueColor: AlwaysStoppedAnimation<Color>(HifzuPalette.purple),
  ),
)
```

### 15.2 Retention Ring

```dart
HifzuProgressRing(
  value: retentionScore,  // 0–100
  size: 64,
  strokeWidth: 6,
  color: HifzuPalette.purple,
  trackColor: HifzuPalette.softPurple,
)
```

Use `color: HifzuPalette.warning` for scores < 50 and `color: HifzuPalette.success` for scores ≥ 90.

### 15.3 Step Indicator (Planned)

For multi-step flows (mission creation, onboarding):
- Dots: filled `purple` for complete, `softPurple` for current, `border` for future
- Connected by `border`-color line
- No step numbers visible — dots only

### 15.4 Circular Spinner

```dart
const SizedBox.square(
  dimension: 18,
  child: CircularProgressIndicator(strokeWidth: 2, color: HifzuPalette.purple),
)
```

Inline (inside button): `color: Colors.white`  
On light background: `color: HifzuPalette.purple`  
Inside dark card: `color: Colors.white`

---

## 16. Loading States

### 16.1 Async Value View

`AsyncValueView` (in `mobile/lib/core/widgets/async_value_view.dart`) handles all three states:

```dart
AsyncValueView(
  value: ref.watch(someProvider),
  onRetry: () => ref.invalidate(someProvider),
  data: (value) => ...,
)
```

Error copy: always Malay, always actionable:
- Network errors → 'Ralat berlaku. Sila cuba semula.'
- Never expose raw exception strings

### 16.2 Skeleton Loading (Planned V2.1)

Shimmer animation for content placeholders. Token values:
- Shimmer base: `surfaceAlt`
- Shimmer highlight: `lavender`
- Shimmer duration: `gentle` (400ms), linear
- Skeleton card height: matches its target card height exactly

Until V2.1 ships: use `CircularProgressIndicator` centered on `cream` scaffold — never show empty white boxes.

### 16.3 Content Fade-in

When async data resolves, use `AnimatedOpacity` or `AnimatedSwitcher`:
```dart
AnimatedSwitcher(
  duration: HifzuMotion.contentFadeDuration, // 200ms
  child: dataWidget,
)
```

---

## 17. Empty States

**Source file**: `mobile/lib/core/widgets/hifzu_empty_state.dart`

### 17.1 Standard Empty State

```dart
HifzuEmptyState(
  icon: Icons.task_alt_rounded,
  title: 'Tiada Murajaah Hari Ini',
  message: 'Anda telah menyelesaikan semua ulangkaji. Teruskan hafazan!',
)
```

Structure: 56×56 icon badge (`softPurple` background, `purple` icon) → `lg` gap → `titleMedium` title → `sm` gap → `bodySmall` message.

### 17.2 Variant Rules

| Situation | Icon | Title style | CTA |
|---|---|---|---|
| No items (neutral) | `task_alt_rounded` | Neutral | None |
| First-run / onboarding | `auto_stories_rounded` | Inviting | `FilledButton` |
| Error / can't load | `wifi_off_rounded` | Factual | `OutlinedButton('Cuba semula')` |
| Completion / all done | `check_circle_rounded` | Celebratory | `FilledButton('Mulakan semula')` |

### 17.3 Empty State Copy Rules

- Title: max 5 words, always factual or positive — never apologetic
- Message: max 2 sentences, explain what to do next
- No empty states with both title and zero message — always provide next-step guidance
- Avoid "There's nothing here" — always state what is expected to be here

---

## 18. Premium Interaction Rules

### 18.1 Haptic Feedback Map

```dart
// Selection — tap on a card or list item
HapticFeedback.selectionClick();

// Success — session complete, streak achieved, memorisation confirmed
HapticFeedback.lightImpact();

// Achievement — badge earned, XP milestone
HapticFeedback.mediumImpact();

// Error / warning — failed validation, invalid input
HapticFeedback.heavyImpact(); // use sparingly — once per error event, not per keystroke
```

**Never** vibrate on: page navigation, tab switches, or routine button taps.

### 18.2 Scroll Physics

Use `BouncingScrollPhysics` everywhere — it matches the parchment/page metaphor. Never `ClampingScrollPhysics` (Android default feels mechanical for this product).

```dart
ListView(
  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
  ...
)
```

### 18.3 Refresh

Pull-to-refresh on list screens:

```dart
RefreshIndicator(
  color: HifzuPalette.purple,
  backgroundColor: HifzuPalette.surface,
  onRefresh: () => ref.refresh(someProvider.future),
  child: ListView(...),
)
```

### 18.4 Long Press

Not used for primary actions. If a card has a long-press action, always provide:
- A visual affordance (more_vert icon or subtle "hold" hint)
- A `tooltip` via `Tooltip` widget
- The same action as a regular tap alternative via a secondary CTA

### 18.5 Swipe-to-Dismiss

Used only for deletable items. Always:
- Show a `danger`-colored background with a trash icon during the swipe reveal
- Request confirmation in a dialog before finalising deletion of non-trivially recoverable content
- Provide undo in a `SnackBar` for 4 seconds

---

## 19. Accessibility

### 19.1 Tap Targets

All interactive elements: minimum 48×48px. Enforced by theme defaults:
- `FilledButton`: `Size.fromHeight(52)` ✓
- `OutlinedButton`: `Size(48, 48)` ✓
- `IconButton`: `Size(44, 44)` — use `Semantics` wrapper to expand to 48 if needed
- `TextButton`: `Size(48, 44)` ✓

### 19.2 Colour Contrast

All text must meet WCAG AA (4.5:1 for body, 3:1 for large text):

| Foreground | Background | Ratio | Status |
|---|---|---|---|
| `ink` (#241F4B) on `cream` (#FAF8F5) | — | 13.7:1 | ✓ AAA |
| `ink` on `surface` (#FFFFFF) | — | 14.1:1 | ✓ AAA |
| `muted` (#7E7897) on `cream` | — | 4.7:1 | ✓ AA |
| `deepPurple` (#4A36D8) on `surface` | — | 7.2:1 | ✓ AA |
| `purple` (#6C4CF1) on `surface` | — | 5.1:1 | ✓ AA |
| White on `purple` (#6C4CF1) | — | 4.1:1 | ✓ AA large |
| `danger` (#EF4444) on `dangerSoft` | — | 4.6:1 | ✓ AA |

**Never** convey information through colour alone. Always pair colour with an icon or label.

### 19.3 Semantic Labels

All interactive icons must have `tooltip` (renders as `semanticLabel`):
```dart
IconButton(tooltip: 'Keluar', icon: Icon(Icons.close), onPressed: ...)
```

Images and decorative icons:
```dart
Icon(Icons.star, semanticLabel: null)              // decorative — exclude from tree
Icon(Icons.check_circle, semanticLabel: 'Betul')   // informative — label it
```

### 19.4 Quran Text Accessibility

Screen readers should announce Quran text correctly. Always wrap in `Semantics`:
```dart
Semantics(
  label: 'Ayah ${ayahNumber}: ${ayahText}',
  child: QuranText(ayahText),
)
```

Avoid setting `excludeSemantics: true` on Quran content — blind users of screen readers have the same right to access Quran text.

### 19.5 RTL Layout

The app targets Malay-speaking users — UI language is left-to-right. Arabic Quran text is right-to-left within its own `TextDirection.rtl` context. **Never** set the global `TextDirection` to RTL — only local Quran text widgets use it.

---

## 20. Flutter Implementation Strategy

### 20.1 Token Hierarchy

```
mobile/lib/core/theme/
├── hifzu_palette.dart       Color tokens, shadow lists
├── hifzu_spacing.dart       HifzuSpacing + HifzuRadii
├── hifzu_typography.dart    Type styles + Quran font helpers
├── hifzu_motion.dart        Duration + curve tokens + PageTransitionBuilder
└── hifzu_theme.dart         ThemeData assembly (light + dark)

mobile/lib/core/widgets/
├── hifzu_card.dart          HifzuCard, HifzuHeroCard
├── hifzu_empty_state.dart   HifzuEmptyState
├── hifzu_progress_ring.dart HifzuProgressRing
├── hifzu_status_pill.dart   HifzuStatusPill + HifzuPillTone
├── hifzu_result_stat.dart   HifzuResultStat
├── quran_text.dart          QuranText + QuranTextSize
└── async_value_view.dart    AsyncValueView (error + loading + data)
```

### 20.2 How to Use Tokens

**Always reference tokens, never magic numbers:**
```dart
// ✓
padding: const EdgeInsets.all(HifzuSpacing.lg),
borderRadius: BorderRadius.circular(HifzuRadii.xl),
color: HifzuPalette.softPurple,

// ✗
padding: const EdgeInsets.all(16),
borderRadius: BorderRadius.circular(24),
color: const Color(0xFFF4F1FF),
```

**Access theme colours through ThemeData only at the top of the widget tree:**
```dart
// For theme-adaptive color (light/dark switch aware):
Theme.of(context).colorScheme.primary

// For explicit HIFZU token (always the same regardless of theme — use when intentional):
HifzuPalette.purple
```

### 20.3 Composing New Widgets

Follow this checklist for every new widget:
1. Is it a one-liner? Use existing theme — no new widget needed
2. Does it repeat across 3+ screens? Extract to `core/widgets/`
3. Does it carry domain logic? Keep it in the feature folder, not core
4. Does it need color props? Accept `Color?` with a sensible default, not `bool isDanger`
5. Does it need animation? Reference `HifzuMotion` tokens — never hard-code `Duration(milliseconds: 300)`

### 20.4 Theme Extension Approach

When adding a genuinely new visual concept that has no Material equivalent, use `ThemeExtension`:

```dart
@immutable
class HifzuAchievementTheme extends ThemeExtension<HifzuAchievementTheme> {
  const HifzuAchievementTheme({required this.badgeColor, required this.badgeSurface});
  final Color badgeColor;
  final Color badgeSurface;
  @override HifzuAchievementTheme copyWith({Color? badgeColor, Color? badgeSurface}) => ...;
  @override HifzuAchievementTheme lerp(HifzuAchievementTheme? other, double t) => ...;
}
```

Register in `ThemeData.extensions`. Read with `Theme.of(context).extension<HifzuAchievementTheme>()!`.

### 20.5 Testing Design-System Widgets

Every widget in `core/widgets/` must have a corresponding test in `test/core/widgets/`. Tests verify:
- Default render (no props) does not throw
- Color tokens are correctly applied (find by color in widget tree)
- Tap callbacks fire when `onTap` is set
- Semantic labels are present when required

### 20.6 Performance Constraints

- `QuranText` loads Amiri Quran asynchronously — call `QuranText.preload()` at startup in `main()` before `runApp()`
- `HifzuMotion.pulseControllerDuration` (900ms) animations use `AnimationController` — always `dispose()` the controller in the `State.dispose()` override
- Never call `AnimationController.repeat()` in `initState()` — only when the animation actually starts (prevents `pumpAndSettle` timeouts in tests)
- `HifzuHeroCard` uses `LinearGradient` — do not place it inside a frequently-rebuilding `ListView` without `const`

### 20.7 Adding Dark Mode Support

When activating dark mode in a new feature:
1. Surface checks: `HifzuPalette.surface` → use `Theme.of(context).colorScheme.surface` if it must adapt
2. Text checks: explicit `color: HifzuPalette.ink` → pass through `DefaultTextStyle` or use theme text styles
3. Test: run tests with `ThemeData = hifzuDarkTheme` wrapped around the widget

---

## Appendix A — Design Decision Log

| Decision | Rationale |
|---|---|
| Purple as primary (not green) | Islamic green is success feedback. Purple differentiates the brand and avoids conflicting with semantic color. |
| Cream scaffold (not white) | Warm parchment feel reduces glare during extended recitation sessions, especially in low-light night sessions. |
| No tab bar inside session pages | Session screens are linear flows. Tabs imply parallel exploration — incompatible with focused memorisation. |
| `border` on all cards (no borderless float) | Defined edges read better on cream backgrounds where shadow contrast is subtle. Cards on white use shadow only, but HIFZU's cream background demands a border. |
| `w800` for titles (not w700) | Poppins w700 feels thin on mobile at <20px. w800 provides the visual authority a premium educational product needs. |
| No `ToastMessage` / Flushbar | `SnackBar` with `floating` behavior is sufficient and less distracting during recitation focus. |
| Pulse animation NOT in `initState()` | Starts only when recording begins — avoids infinite animation loop that freezes `pumpAndSettle` in widget tests. |
| `useSafeArea: true` on all sheets | Handles bottom notch on modern phones without manual `MediaQuery.padding` calculation inside the sheet. |

---

*Last updated: 2026-06-28*  
*Owner: Design System*  
*Next review: Before V3 feature cycle*
