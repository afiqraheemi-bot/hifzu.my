# QCF/QPC Mushaf Rendering Research Spike

Status: Research draft
Branch: feature/quran-mushaf-renderer-research

## Objective

Determine the safest technical path for HIFZU to build a Mushaf-quality Quran Browser renderer while preserving the existing Unicode learning renderer.

## Current HIFZU Baseline

The current V1 renderer is:

- Unicode Quran text
- bundled `AmiriQuran`
- Flutter `Text`
- `QuranText`
- designed for learning cards, Hafazan, Murajaah, Semak Bacaan, and compact UI surfaces

This should remain in place. It is not a page-aware Mushaf renderer.

## Option Research

### QCF v1

Data source:

- Quran Complex / legacy QCF font ecosystem

Font source:

- QCF page fonts, often distributed in page-specific or range-specific forms

License status:

- Must be verified before redistribution. Treat as unresolved until legal review.

Completeness:

- Full Quran possible, depending on selected package.

Page support:

- Strong.

Line support:

- Strong if source includes page line layout.

Word coordinate support:

- Usually not enough alone. Requires additional metadata or generated coordinates.

Flutter compatibility:

- Feasible as bundled font assets.

Web compatibility:

- Feasible, but must be validated on CanvasKit.

Android/iOS compatibility:

- Feasible, with asset-size and font registration considerations.

Asset size:

- Medium to high depending on number of fonts.

Implementation complexity:

- Medium-high.

Risk:

- Licensing and font-version mismatch.

### QCF v2

Data source:

- Quran Foundation references QCF V2 as a glyph-code strategy for pixel-perfect Mushaf rendering.

Font source:

- QCF V2-compatible fonts.

License status:

- Must be verified against the actual source package and intended app distribution.

Completeness:

- Full Quran feasible.

Page support:

- Strong.

Line support:

- Strong when paired with page data.

Word coordinate support:

- Possible if using Quran Foundation API resources or generated glyph bounds.

Flutter compatibility:

- Good candidate.

Web compatibility:

- Good candidate, but requires CanvasKit QA.

Android/iOS compatibility:

- Good candidate.

Asset size:

- Medium to high.

Implementation complexity:

- Medium-high.

Risk:

- Requires careful data/font version locking.

### QPC Fonts

Data source:

- King Fahd Quran Printing Complex / Quran Publishing Complex ecosystem.

Font source:

- QPC / Madani Mushaf fonts.

License status:

- Must be verified. This is a release blocker before bundling in HIFZU.

Completeness:

- Full Quran likely.

Page support:

- Strong.

Line support:

- Strong with matching page data.

Word coordinate support:

- Requires metadata.

Flutter compatibility:

- Feasible if fonts are available as app assets.

Web compatibility:

- Feasible but must be tested.

Android/iOS compatibility:

- Feasible.

Asset size:

- Medium to high.

Implementation complexity:

- High if page-specific fonts are required.

Risk:

- Licensing, versioning, and exact glyph mapping.

### King Fahd Complex Fonts

Data source:

- Official Quran Complex resources if accessible and licensed.

Font source:

- Official complex fonts.

License status:

- Requires explicit review. Do not assume redistribution is allowed.

Completeness:

- Potentially full.

Page support:

- Strong when paired with official page data.

Line support:

- Strong.

Word coordinate support:

- Unknown without additional metadata.

Flutter compatibility:

- Feasible.

Web compatibility:

- Feasible with QA.

Android/iOS compatibility:

- Feasible.

Asset size:

- Unknown until package selected.

Implementation complexity:

- High.

Risk:

- Legal clarity and data access.

### Quran Foundation Glyph/Code Data

Data source:

- Quran Foundation API/docs.

Font source:

- QCF-compatible fonts.

License status:

- Must be reviewed against their terms before production use.

Completeness:

- Intended for complete Quran rendering.

Page support:

- Strong.

Line support:

- Strong.

Word coordinate support:

- Good path if using their rendering and layout resources.

Flutter compatibility:

- Strong candidate.

Web compatibility:

- Strong candidate with CanvasKit validation.

Android/iOS compatibility:

- Strong candidate.

Asset size:

- Medium to high depending on cached data/fonts.

Implementation complexity:

- Medium-high.

Risk:

- API dependency, licensing, and offline packaging decisions.

### QUL / Tarteel Data

Data source:

- QUL by Tarteel.

Font source:

- QPC/QCF-compatible glyph/font resources as documented.

License status:

- Must be reviewed per dataset/resource. Do not treat all QUL data as automatically redistributable.

Completeness:

- Strong Quran data ecosystem.

Page support:

- Strong candidate.

Line support:

- Strong candidate.

Word coordinate support:

- Strong candidate for future live recitation if available for selected Mushaf.

Flutter compatibility:

- Strong candidate.

Web compatibility:

- Strong candidate with validation.

Android/iOS compatibility:

- Strong candidate.

Asset size:

- Medium to high.

Implementation complexity:

- Medium-high.

Risk:

- Licensing and data transformation correctness.

### Quran.com Rendering Resources

Data source:

- Quran.com image/glyph resources and Quran Foundation ecosystem.

Font source:

- QCF/QPC-compatible resources.

License status:

- Must be checked per repository/package.

Completeness:

- Strong.

Page support:

- Strong.

Line support:

- Strong.

Word coordinate support:

- Strong if using generated glyph bounds/images.

Flutter compatibility:

- Page images are easy. Glyph/text path requires font/data import.

Web compatibility:

- Page images are easy. Glyph path requires QA.

Android/iOS compatibility:

- Page images are easy. Glyph path requires QA.

Asset size:

- High for images. Medium-high for glyph/font data.

Implementation complexity:

- Page images: medium. Glyph + coordinates: high.

Risk:

- Accessibility and licensing if using images directly.

### Quran Android Approach

Data source:

- Public product approach uses Madani-compliant page images.

Font source:

- Not required for page images.

License status:

- Their assets/license cannot be assumed usable by HIFZU.

Completeness:

- Full Quran in product.

Page support:

- Excellent.

Line support:

- Excellent.

Word coordinate support:

- Requires overlays.

Flutter compatibility:

- Images are straightforward.

Web compatibility:

- Images are straightforward.

Android/iOS compatibility:

- Images are straightforward.

Asset size:

- High.

Implementation complexity:

- Medium.

Risk:

- Asset size, accessibility, and licensing.

## Rendering Approach Comparison

### A. Unicode Text + AmiriQuran

Best for:

- Hafazan cards
- Murajaah cards
- Semak Bacaan result text
- Compact Quran snippets

Not best for:

- Mushaf page fidelity
- line-exact page navigation
- live word coordinate highlight

### B. QCF Glyph Text

Best for:

- Page-aware Mushaf rendering
- fixed lines
- better glyph fidelity than Unicode paragraph text

Limitations:

- accessibility needs semantic overlay
- glyph codes are not normal Quran Unicode text
- requires correct font version

### C. Page Image Rendering

Best for:

- fastest path to perfect visual page fidelity
- release-safe visual rendering after licensing

Limitations:

- large assets
- text selection/accessibility needs overlay
- word highlight requires coordinate metadata

### D. Canvas/Custom Painter Rendering

Best for:

- exact visual control
- future live highlighting
- custom zoom/pan

Limitations:

- high engineering complexity
- needs strong rendering tests

### E. Hybrid Glyph + Coordinates

Best for:

- HIFZU long-term architecture
- Mushaf fidelity
- future word highlight
- accessibility through semantic overlay

Limitations:

- data import complexity
- coordinate validation
- font/data version locking

## Best Recommended Architecture

Use hybrid glyph + coordinates.

Short-term prototype:

- Juz Amma only
- hidden debug route
- one selected Mushaf edition
- one verified font/data source
- no production navigation

Long-term:

- full Quran page-aware renderer
- coordinate overlay
- semantic Unicode layer
- Quran Browser V2 integration

## Flutter Feasibility Findings

Can QCF page fonts be loaded in Flutter?

- Yes. Flutter supports bundled font assets.

Can page-specific fonts be bundled?

- Yes, but large font counts increase asset and maintenance cost.

Can glyph codes render correctly in Text/RichText?

- Likely yes if the correct font is used and line wrapping is fixed, but it must be validated per renderer and platform.

Can words be individually highlighted?

- Yes, but the safe path is overlay coordinates, not splitting sensitive glyph runs arbitrarily.

Can line wrapping be fixed to Mushaf lines?

- Yes. The renderer must render known lines, not let Flutter paragraph wrapping decide.

Does CanvasKit affect QCF rendering?

- It can. CanvasKit still renders the font. However, QCF glyph rendering reduces reliance on complex Unicode mark positioning compared with raw Uthmani Unicode text.

Can this work offline?

- Yes, if fonts and page data are bundled or cached.

## Future Live Recitation Highlight

The safe mapping is:

```text
Deepgram / alignment token
→ normalized QuranWordIndex
→ MushafWord
→ WordBoundingBox
→ overlay highlight
```

Do not derive live highlight positions from dynamic text measurements in production. Store or generate page coordinates from a verified pipeline.

## Implementation Phases

### Phase 0: Research

Goal:

- Select data/font candidate.
- Resolve licensing.
- Define import schema.

Files likely affected:

- `docs/RFC/RFC-005-QURAN-RENDERING-ARCHITECTURE.md`
- `docs/research/QCF_QPC_MUSHAF_RENDERING_SPIKE.md`

Estimated effort:

- 2-4 days.

Risks:

- licensing ambiguity.

Success criteria:

- CTO-approved source and architecture.

### Phase 1: Juz Amma Prototype

Goal:

- Render a hidden Mushaf page view for Juz Amma.

Files likely affected:

- `mobile/pubspec.yaml`
- `mobile/assets/fonts/mushaf/`
- `mobile/assets/quran/mushaf/`
- `mobile/lib/features/quran_mushaf/`
- `mobile/test/features/quran_mushaf/`

Estimated effort:

- 1-2 weeks.

Risks:

- font/data mismatch.

Success criteria:

- fixed page and line rendering for selected pages.

### Phase 2: Full Quran Data Import

Goal:

- Import all page/line/glyph metadata.

Files likely affected:

- `tools/quran_mushaf_import/`
- `mobile/assets/quran/mushaf/`
- `mobile/test/quran_integrity/`

Estimated effort:

- 1-2 weeks.

Risks:

- integrity checks, asset size.

Success criteria:

- 604 pages pass checksum and line-count tests.

### Phase 3: Quran Browser V2

Goal:

- Use Mushaf Renderer for reading pages.

Files likely affected:

- `mobile/lib/features/hafazan/presentation/pages/quran_browser_page.dart`
- `mobile/lib/features/hafazan/presentation/pages/surah_detail_page.dart`
- `mobile/lib/features/quran_mushaf/`

Estimated effort:

- 1-2 weeks.

Risks:

- navigation and responsive UX.

Success criteria:

- Quran Browser uses page-aware Mushaf view without affecting learning cards.

### Phase 4: Word Coordinate Highlight

Goal:

- Add word highlight overlay.

Files likely affected:

- `mobile/lib/features/quran_mushaf/domain/`
- `mobile/lib/features/quran_mushaf/presentation/`
- `mobile/test/features/quran_mushaf/`

Estimated effort:

- 1-2 weeks.

Risks:

- coordinate drift across devices.

Success criteria:

- word highlight aligns at 360, 390, 430px and tablet widths.

### Phase 5: Live Recitation Integration

Goal:

- Connect live alignment results to Mushaf word coordinates.

Files likely affected:

- `mobile/lib/features/live_recitation/`
- `mobile/lib/features/quran_mushaf/`
- backend live streaming files only after V2 approval

Estimated effort:

- 2-4 weeks after streaming backend proof.

Risks:

- STT latency, transcript instability, child Arabic accuracy.

Success criteria:

- confirmed words highlight live without red interruptions.

## Testing Strategy

- Quran source integrity tests
- glyph code integrity tests
- font registration tests
- page count: 604 pages
- page line count tests
- known page golden tests
- Juz Amma smoke tests
- cross-platform visual QA: Web CanvasKit, Android, iOS
- coordinate overlay tests
- zoom/pan tests
- semantic accessibility tests
- no fallback font tests
- live word index mapping tests

## Risk Register

| Risk | Severity | Mitigation |
|---|---:|---|
| Licensing unclear | P0 | Legal/source approval before bundling |
| Wrong font for glyph data | P0 | Lock font/data versions and checksums |
| Quran text corruption | P0 | Import checksums and independent review |
| Page layout mismatch | P0 | Golden tests against verified pages |
| Coordinates drift | P1 | Normalize coordinate system and test responsive scaling |
| Accessibility regression | P1 | Add semantic Unicode overlay |
| Large app size | P1 | Start with Juz Amma, then evaluate lazy asset delivery |
| CanvasKit rendering difference | P1 | Cross-platform visual QA |
| Live highlight mismatch | P1 | Confirmed-word-only MVP |

## Recommendation

QCF/QPC is feasible and is the correct direction for HIFZU Mushaf rendering.

Recommended source path:

1. First preference: Quran Foundation / QUL data if licensing permits the exact planned distribution.
2. Backup visual path: page images with coordinate overlays if glyph font licensing or shaping proves risky.
3. Keep Tanzil-style verified Unicode text as semantic/reference text, not as the only renderer for Mushaf view.

Recommended font strategy:

- Do not mix QCF/QPC data and fonts from different versions.
- Bundle only approved font assets.
- Lock checksums.
- Use no fallback fonts in Mushaf Renderer.

Recommended next spike:

- Phase 1 Juz Amma prototype behind a debug route.
- Render one or two pages with fixed lines.
- Add visual goldens and coordinate overlay proof.

Do not replace Hafazan, Murajaah, Semak Bacaan, or compact cards with Mushaf Renderer.
