# HIFZU Mushaf Asset Foundation

This folder is reserved for the future page-aware Mushaf Renderer.

Do not load these assets in production until the renderer and licensing review are complete.

## Proposed Structure

```text
mobile/assets/quran/mushaf/
├── fonts/
├── pages/
├── glyphs/
├── words/
└── metadata/
```

## Folder Purpose

- `fonts/`: approved QCF/QPC/Mushaf font assets.
- `pages/`: generated page metadata JSON.
- `glyphs/`: generated glyph mapping JSON.
- `words/`: generated word mapping JSON.
- `metadata/`: manifest, checksums, license notes, coordinate data.

## Integrity Rules

- Fonts and glyph data must be version-locked together.
- Every generated JSON file must include a schema version and checksum.
- Quran source text must never be mutated by the import process.
- Licensing must be approved before production bundling.
