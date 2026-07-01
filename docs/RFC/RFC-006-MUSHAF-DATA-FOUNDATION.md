# RFC-006: Mushaf Data Foundation

Status: Research draft
Branch: feature/mushaf-data-foundation
Owner: HIFZU Infrastructure

## Purpose

Prepare the asset, metadata, checksum, licensing, and conversion foundation for a future HIFZU Mushaf Renderer.

This RFC does not implement the renderer. It defines how external Mushaf datasets should be transformed into stable HIFZU-owned internal assets.

## Non-Goals

- No Flutter UI changes.
- No production widget changes.
- No Quran source text mutation.
- No AI engine changes.
- No live recitation integration.
- No production asset import until licensing is approved.

## Proposed Asset Layout

Canonical Flutter asset root:

```text
mobile/assets/quran/mushaf/
├── README.md
├── fonts/
│   └── .gitkeep
├── pages/
│   └── .gitkeep
├── glyphs/
│   └── .gitkeep
├── words/
│   └── .gitkeep
└── metadata/
    └── .gitkeep
```

Rationale:

- `fonts/` stores approved QCF/QPC page or glyph fonts.
- `pages/` stores page-level JSON records, one file per page.
- `glyphs/` stores glyph-code mapping records.
- `words/` stores word-index mapping records.
- `metadata/` stores manifests, checksums, version lock files, and license notes.

Nothing in this folder should be used by production Flutter until the Mushaf Renderer is explicitly implemented.

## Internal Formats

All internal files should be deterministic JSON with sorted keys where possible. Every generated file should include a `schema_version`, `source`, `source_version`, and `checksum`.

### Page Metadata

Suggested file:

```text
mobile/assets/quran/mushaf/pages/page_001.json
```

Shape:

```json
{
  "schema_version": 1,
  "mushaf_id": "madani_qpc",
  "page_number": 1,
  "juz_number": 1,
  "hizb_number": 1,
  "surah_ranges": [
    {
      "surah_number": 1,
      "ayah_start": 1,
      "ayah_end": 7
    }
  ],
  "line_count": 15,
  "lines": ["001:01", "001:02"],
  "font_family_key": "qpc_page_001",
  "coordinate_system": {
    "width": 1024,
    "height": 1600,
    "unit": "normalized"
  },
  "source": "quran_foundation_or_qul",
  "source_version": "TBD",
  "checksum": "sha256:TBD"
}
```

### Line Metadata

Line records can be embedded in page files or stored separately if payload size grows.

Shape:

```json
{
  "id": "001:01",
  "page_number": 1,
  "line_number": 1,
  "line_type": "surah_name",
  "surah_number": 1,
  "ayah_start": null,
  "ayah_end": null,
  "word_ids": [],
  "glyph_run_ids": ["001:01:run_01"],
  "baseline_y": 0.091
}
```

Allowed `line_type` values:

- `surah_name`
- `basmala`
- `ayah`
- `mixed`
- `sajdah_marker`
- `empty`

### Word Metadata

Suggested file:

```text
mobile/assets/quran/mushaf/words/page_001_words.json
```

Shape:

```json
{
  "schema_version": 1,
  "page_number": 1,
  "words": [
    {
      "id": "001:003:001:001",
      "page_number": 1,
      "line_number": 3,
      "surah_number": 1,
      "ayah_number": 1,
      "word_index_global": 1,
      "word_index_in_ayah": 1,
      "uthmani_text": "بِسْمِ",
      "simple_text": "بسم",
      "normalized_key": "بسم",
      "glyph_code": "TBD",
      "glyph_run_id": "001:03:run_01",
      "coordinate_id": "001:003:001:001"
    }
  ],
  "checksum": "sha256:TBD"
}
```

### Glyph Mapping

Suggested file:

```text
mobile/assets/quran/mushaf/glyphs/page_001_glyphs.json
```

Shape:

```json
{
  "schema_version": 1,
  "page_number": 1,
  "font_family_key": "qpc_page_001",
  "glyph_runs": [
    {
      "id": "001:03:run_01",
      "page_number": 1,
      "line_number": 3,
      "font_family_key": "qpc_page_001",
      "glyph_text": "TBD",
      "word_start_id": "001:003:001:001",
      "word_end_id": "001:003:001:004",
      "direction": "rtl"
    }
  ],
  "checksum": "sha256:TBD"
}
```

### Word Coordinates

Suggested file:

```text
mobile/assets/quran/mushaf/metadata/page_001_coordinates.json
```

Shape:

```json
{
  "schema_version": 1,
  "page_number": 1,
  "coordinate_system": {
    "width": 1024,
    "height": 1600,
    "unit": "normalized"
  },
  "coordinates": [
    {
      "word_id": "001:003:001:001",
      "x": 0.74,
      "y": 0.16,
      "width": 0.08,
      "height": 0.03
    }
  ],
  "checksum": "sha256:TBD"
}
```

Coordinates should be stored in normalized page space unless the source provides a stable pixel coordinate system. A normalized system is safer for Flutter scaling across phones, tablets, and web.

## Versioning Strategy

Each Mushaf dataset release should have a manifest:

```text
mobile/assets/quran/mushaf/metadata/manifest.json
```

Suggested fields:

```json
{
  "schema_version": 1,
  "dataset_id": "hifzu_mushaf_madani_qpc",
  "dataset_version": "0.1.0",
  "mushaf_id": "madani_qpc",
  "font_version": "TBD",
  "coordinate_version": "TBD",
  "source": "TBD",
  "source_license": "TBD",
  "page_count": 604,
  "generated_at": "TBD",
  "generator": "tools/mushaf/convert_qcf.dart",
  "checksums": {
    "pages": "sha256:TBD",
    "glyphs": "sha256:TBD",
    "words": "sha256:TBD",
    "coordinates": "sha256:TBD",
    "fonts": "sha256:TBD"
  }
}
```

Version rules:

- Increment patch for converter-only output changes that preserve identity.
- Increment minor for source dataset updates or coordinate recalculation.
- Increment major for Mushaf edition, font family, or glyph-code changes.

## Asset Loading Strategy

Phase 1 should load Juz Amma data from bundled JSON assets.

Recommended loading layers:

```text
MushafAssetBundle
→ MushafManifestLoader
→ MushafPageRepository
→ MushafPageCache
→ MushafRenderer
```

Production guidance:

- Load the manifest first.
- Validate manifest schema version.
- Lazy-load page JSON on demand.
- Cache adjacent pages.
- Do not load all 604 pages at app startup.
- Keep fonts bundled once licensing is approved.
- Keep remote dataset updates out of V1/V2 until a Quran integrity review process exists.

## Integrity Checksums

The converter must generate:

- per-file SHA-256 checksums
- per-folder aggregate checksums
- manifest checksum
- source input checksum

Integrity tests should assert:

- page count is 604
- expected line count per page
- every word maps to a surah/ayah/word index
- every coordinate maps to a known word
- every glyph run uses a registered font family
- no fallback font is required
- manifest checksums match generated files

## Upgrade Strategy

Every dataset upgrade should follow this process:

1. Import into a temporary output folder.
2. Generate checksums.
3. Run integrity tests.
4. Run visual golden tests for selected pages.
5. Run cross-platform smoke tests.
6. Review license and source notes.
7. Replace the bundled dataset only after review.

Never update fonts and glyph data independently. They are version-coupled.

## Licensing Considerations

Licensing is a release blocker.

Do not bundle QCF, QPC, Quran Foundation, QUL, Quran.com, Quran Android, or King Fahd Complex assets until redistribution rights are verified for:

- mobile apps
- web apps
- commercial use
- offline bundling
- modified/converted JSON outputs
- generated coordinate metadata
- app-store distribution

The manifest must include source and license metadata.

## Font Version Compatibility

Glyph text is only valid with the matching font version.

Rules:

- Store font checksums in the manifest.
- Store font family keys in page/glyph records.
- Do not allow fallback fonts.
- Do not mix QCF v1 and QCF v2 data.
- Do not mix QPC glyph data with unrelated fonts.

## Coordinate Version Compatibility

Coordinates are only valid for the exact page layout, font, glyph data, and page aspect ratio used when generated.

Rules:

- Store coordinate version separately from dataset version.
- Store coordinate source and generation method.
- Store coordinate system dimensions.
- Run coordinate overlay tests after font or renderer changes.

## Recommended Source Direction

Safest long-term direction:

1. Quran Foundation or QUL/Tarteel as primary candidates if licensing allows.
2. QCF/QPC fonts locked to the exact glyph dataset version.
3. Quran.com-style page image or generated coordinate fallback if glyph rendering proves unstable.
4. Quran Android-style page images only if licensing and accessibility overlays are resolved.

## Rollback Strategy

The Mushaf Renderer should be isolated behind a feature flag until production-ready.

Rollback means:

- disable Mushaf Renderer feature flag
- keep Quran Browser on existing Unicode renderer
- retain learning renderer unchanged

No data import should alter the canonical Quran text used by Hafazan, Murajaah, or Semak Bacaan.
