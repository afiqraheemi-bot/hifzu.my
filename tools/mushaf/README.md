# HIFZU Mushaf Converter Tooling

This folder is reserved for converter tooling that transforms external QCF/QPC/Quran Foundation/QUL datasets into HIFZU's internal Mushaf schema.

The converter must not write production Flutter code. It should only generate versioned assets under:

```text
mobile/assets/quran/mushaf/
```

## Proposed Pipeline

```text
external dataset
→ source parser
→ schema normalizer
→ integrity validator
→ checksum writer
→ HIFZU asset writer
```

## Required Outputs

- page metadata
- line metadata
- word metadata
- glyph mapping
- word coordinates when available
- manifest
- checksums
- license/source notes

## Validation

The converter should fail hard if:

- a page is missing
- a word has no surah/ayah mapping
- a glyph run references an unknown font
- a coordinate references an unknown word
- checksums do not match
- source license metadata is missing
