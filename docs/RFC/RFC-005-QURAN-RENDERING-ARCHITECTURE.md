# RFC-005: Quran Rendering Architecture

Status: Research draft
Branch: feature/quran-mushaf-renderer-research
Owner: HIFZU Engineering

## Context

HIFZU V1 uses a Unicode learning renderer:

- `QuranText`
- bundled `AmiriQuran`
- Flutter `Text`
- generous Quran line height
- explicit RTL, zero letter spacing, and Quran font isolation

This is acceptable for learning cards, Hafazan, Murajaah, Semak Bacaan, and AI feedback. It is not the correct long-term architecture for guaranteed Mushaf-quality page rendering, page navigation, or future word-coordinate highlighting.

HIFZU will adopt a dual renderer architecture.

## Decision

HIFZU should maintain two Quran rendering paths:

1. Learning Renderer
   - Unicode Quran text
   - bundled Amiri Quran font
   - Flutter `Text` through `QuranText`
   - optimized for compact learning surfaces

2. Mushaf Renderer
   - QCF/QPC glyph-based and page-aware rendering
   - fixed page and line layout
   - future support for word coordinates and live recitation highlight
   - used by Quran Browser V2 and Mushaf View

The Mushaf Renderer should not replace all `QuranText` usage. It should replace the Quran Browser reading surface first.

## Evidence

Primary references:

- Quran Foundation font rendering guide: https://api-docs.quran.foundation/docs/tutorials/fonts/font-rendering/
- Quran Foundation page layout guide: https://api-docs.quran.foundation/docs/tutorials/fonts/page-layout/
- QUL / Tarteel glyph-based documentation: https://qul.tarteel.ai/docs/glyph-based
- Quran.com image generator resources: https://github.com/quran/quran.com-images
- Quran Android public product page: https://android.quran.com/
- Flutter web renderers: https://docs.flutter.dev/platform-integration/web/renderers
- Unicode Arabic Mark Rendering report: https://www.unicode.org/reports/tr53/

The consistent pattern across mature Quran products is that high-fidelity Mushaf rendering is page-aware and glyph-aware. Generic Unicode paragraph text can be readable, but it is not the same as verified Mushaf layout.

## Architecture

```text
QuranRenderingEngine
├── LearningRenderer
│   ├── QuranText
│   ├── Unicode ayah text
│   └── AmiriQuran font
│
└── MushafRenderer
    ├── QuranPageRepository
    ├── MushafFontRegistry
    ├── QuranPage
    ├── QuranLine
    ├── QuranGlyphWord
    ├── QuranWordCoordinate
    └── RendererMode
```

## Proposed Interfaces

### QuranRenderingEngine

Responsibilities:

- Select the renderer mode.
- Guard against accidental mutation of Quran source text.
- Provide common metadata for accessibility, search, and future highlight.

Modes:

- `learning`
- `mushafPage`
- `mushafLine`
- `mushafWordHighlight`

### LearningRenderer

Responsibilities:

- Render small Quran text surfaces.
- Preserve existing `QuranText` behavior.
- Avoid glyph-code dependencies in AI feedback, Hafazan, Murajaah, and cards.

### MushafRenderer

Responsibilities:

- Render page-aware Quran content.
- Preserve verified line breaks.
- Use the correct font for each page or glyph code range.
- Provide word-position mapping for highlight overlays.

### QuranPageRepository

Responsibilities:

- Load Mushaf pages.
- Load lines and glyph words.
- Load coordinate metadata.
- Validate page count and line count.

### MushafFontRegistry

Responsibilities:

- Map page number or font family key to bundled font asset.
- Ensure fonts are available offline.
- Prevent accidental fallback fonts.

## Data Model

### MushafPage

```text
id: int
pageNumber: int
mushafId: string
juzNumber: int?
hizbNumber: int?
surahRanges: List<SurahPageRange>
lines: List<MushafLine>
imageAssetPath: string?
fontFamilyKey: string?
width: double
height: double
sourceVersion: string
checksum: string
```

### MushafLine

```text
id: string
pageNumber: int
lineNumber: int
lineType: QuranLineType
surahNumber: int?
ayahStart: int?
ayahEnd: int?
glyphRuns: List<MushafGlyphRun>
words: List<MushafWord>
baselineY: double?
bounds: WordBoundingBox?
```

### MushafWord

```text
id: string
pageNumber: int
lineNumber: int
wordIndexGlobal: int
wordIndexInAyah: int
surahNumber: int
ayahNumber: int
textUthmani: string
textSimple: string
glyphCode: string
fontFamilyKey: string
bounds: WordBoundingBox?
```

### MushafGlyphRun

```text
id: string
pageNumber: int
lineNumber: int
fontFamilyKey: string
glyphText: string
wordStartIndex: int
wordEndIndex: int
direction: rtl
```

### QuranWordCoordinate

```text
wordId: string
pageNumber: int
lineNumber: int
x: double
y: double
width: double
height: double
coordinateSystem: normalized|pixel
sourceVersion: string
```

### WordBoundingBox

```text
x: double
y: double
width: double
height: double
```

### QuranWordIndex

```text
globalWordIndex: int
surahNumber: int
ayahNumber: int
wordIndexInAyah: int
normalizedToken: string
uthmaniToken: string
glyphWordId: string?
```

### RendererMode

```text
learning
mushafPage
mushafLine
mushafWithWordOverlay
```

## Rendering Approach Evaluation

| Approach | Quality | Performance | Zoom | Selection | Word Highlight | Accessibility | Storage | Maintainability |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Unicode Text + AmiriQuran | Medium | High | Good | Good | Hard if split by word | Good | Low | High |
| QCF glyph text | High | High | Good | Limited semantic selection | Possible with word glyph metadata | Needs semantic overlay | Medium | Medium |
| Page image rendering | Very high | High | Good | Poor without overlay | Good with coordinates | Needs semantic overlay | High | Medium |
| Canvas/custom painter | Very high if data is correct | Medium | Excellent | Custom only | Excellent | Custom only | Medium-high | High complexity |
| Hybrid glyph + coordinates | High | Medium-high | Good | Limited native, good semantic overlay | Excellent | Good with hidden semantics | Medium-high | Best long-term |

## Recommended Renderer

Use a hybrid glyph + coordinates renderer.

Phase 1 can use page images or QCF glyph text for Juz Amma. The long-term target should be page-aware glyph text with a coordinate overlay for word highlight.

Why:

- Mushaf text fidelity requires page and line awareness.
- Future live recitation needs stable word positions.
- Quran Browser should not depend on arbitrary paragraph wrapping.
- Accessibility can be preserved through semantic overlays using Unicode text.

## Flutter Feasibility

QCF page fonts can be bundled as Flutter font assets. Flutter can load many font families, but large font sets increase app size and startup considerations.

Glyph codes can render in `Text` or `RichText` if:

- The correct font family is selected.
- Font fallback is prevented.
- Glyph text is not normalized or transformed.
- Lines are fixed and not rewrapped by arbitrary screen width.

Words can be individually highlighted only if:

- Word boundaries are represented as spans or overlay boxes.
- Combining marks/glyph clusters are not split incorrectly.
- Coordinates are used for production-grade highlight.

CanvasKit may affect output, but QCF glyph rendering reduces reliance on complex Unicode mark positioning because glyph codes encode presentation forms more directly. CanvasKit still must render the font correctly.

Offline operation is feasible if fonts and page data are bundled or cached.

## Word Highlight Strategy

For future Live Recitation, do not rely on raw whitespace tokenization in Mushaf view.

Use this mapping:

```text
AI transcript token
→ normalized QuranWordIndex
→ MushafWord
→ QuranWordCoordinate
→ highlight overlay
```

For early prototypes, highlight confirmed words only. Do not show live red errors. Provisional transcript matches should be visually soft and reversible.

## Migration Strategy

### Phase 0: Research

- Confirm source licensing.
- Choose data source and font source.
- Build import format specification.

### Phase 1: Juz Amma Prototype

- Import pages 582-604 or relevant Juz Amma pages.
- Bundle only prototype fonts/data.
- Render fixed page/line view behind a debug route.

### Phase 2: Full Quran Data Import

- Import all 604 Madani pages.
- Add integrity tests and checksums.
- Add page navigation.

### Phase 3: Quran Browser V2

- Replace reading page with Mushaf Renderer.
- Keep surah list and navigation unchanged.
- Keep Learning Renderer for cards.

### Phase 4: Word Coordinate Highlight

- Add word overlay metadata.
- Add tap/select/highlight states.
- Add visual golden tests.

### Phase 5: Live Recitation Integration

- Map live alignment output to Quran word coordinates.
- Highlight confirmed words only.
- Keep batch Semak Bacaan separate.

## Testing Strategy

- Quran integrity tests
- Page count tests: 604 pages
- Line count tests per page
- Glyph-code checksum tests
- Font availability tests
- No fallback font tests
- Page layout golden tests
- Cross-platform smoke tests: Flutter Web CanvasKit, Android, iOS
- Word coordinate overlay tests
- AI word-index mapping tests
- Regression tests for known difficult Quranic marks

## Risks

### Licensing Risk

Quran fonts and glyph datasets may have redistribution constraints. This must be cleared before shipping.

### Font Mismatch Risk

Glyph codes are tightly coupled to specific font versions. A wrong font version can corrupt display.

### Quran Integrity Risk

The renderer must never mutate Quran source text. Import pipelines need checksums and independent review.

### Page Layout Risk

Line breaks must match the selected Mushaf edition. Dynamic wrapping is not acceptable.

### Accessibility Risk

Glyph codes are not semantically readable by screen readers. A semantic Unicode overlay is required.

### Live Highlight Risk

Transcript word indices and Mushaf word indices can diverge around waqf, basmala, repeated words, and ayah boundaries.

## Boundaries

Do not replace `QuranText` globally.

Do not modify AI scoring, tokenizer, normalizer, or Deepgram batch provider.

Do not use QCF glyph text in Semak Bacaan result feedback until the semantic mapping is proven.

Do not ship page images or fonts until licensing is cleared.

## Recommendation

QCF/QPC Mushaf rendering is feasible for HIFZU, but it should be introduced as Quran Browser V2 only. Keep the existing Unicode Learning Renderer for Hafazan, Murajaah, Semak Bacaan, and compact cards.

The next implementation spike should be a Juz Amma-only prototype using one verified source, one font strategy, and a hidden debug route.
