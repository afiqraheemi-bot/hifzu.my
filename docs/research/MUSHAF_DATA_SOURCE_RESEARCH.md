# Mushaf Data Source Research

Status: Research draft
Branch: feature/mushaf-data-foundation

## Research Goal

Compare available Mushaf rendering data sources for HIFZU's future page-aware renderer.

Evaluation criteria:

- source authority
- font availability
- license clarity
- full Quran completeness
- page and line support
- word coordinate support
- Flutter and web compatibility
- asset size
- implementation complexity
- long-term risk

## Source Comparison

| Source | Strength | Weakness | HIFZU Fit |
|---|---|---|---|
| QCF | Mature glyph-based Mushaf font ecosystem | Licensing/versioning can be unclear; page font management can be complex | Strong if legal source and matching data are secured |
| QCF v2 | Better aligned with modern Quran.com/Quran Foundation glyph rendering guidance | Requires exact font/data pairing | Strong candidate |
| QPC / King Fahd Complex | High religious and typographic authority | Redistribution rights must be verified; data access may be constrained | Strong if licensing is explicit |
| Quran Foundation | Clear modern rendering docs, QCF V2-oriented approach, page-aware resources | API/source terms must be reviewed for offline bundling | Best candidate if terms allow |
| Quran.com resources | Production-proven page/glyph/image approach | Repository/package licenses vary; image assets can be large | Good reference and possible fallback |
| Tarteel / QUL | Strong Quran data ecosystem and glyph-based documentation | Dataset-specific licensing must be reviewed | Best candidate if terms allow |
| Quran Android | Proven page-image approach and Madani-compliant UX | App assets cannot be assumed reusable; images need accessibility overlays | Good architecture reference, not automatic source |
| Tanzil-style Unicode text | Excellent verified text reference | Not page/glyph/coordinate renderer by itself | Keep as semantic/reference layer |

## Option Notes

### QCF

QCF is suitable for page-aware rendering when glyph codes and fonts come from the same versioned source.

Risks:

- font/data mismatch
- redistribution rights
- many page-specific fonts
- limited semantic accessibility unless paired with Unicode metadata

### QPC / King Fahd Complex

QPC/King Fahd resources are attractive because of authority and Mushaf fidelity. The blocker is not technical feasibility; it is licensing and repeatable access to exact font/data versions.

### Quran Foundation

Quran Foundation is the strongest research candidate because its documentation explicitly separates Unicode fonts from QCF glyph rendering and page layout. It is aligned with a page-aware rendering model.

Open questions:

- offline bundling rights
- API terms
- font redistribution terms
- coordinate data availability and versioning

### QUL / Tarteel

QUL is also a strong candidate for future Live Recitation because it fits the data-rich direction HIFZU needs: word indices, metadata, and a Quran technology ecosystem.

Open questions:

- exact license per dataset
- whether required glyph/page/coordinate data can be redistributed
- version-locking process

### Quran.com

Quran.com resources are important as a production reference. The page image generator and glyph-bounds architecture show a practical path for pixel-perfect rendering and word highlight.

For HIFZU, use Quran.com as:

- architecture reference
- possible data candidate after license review
- fallback model for generated page images and word bounds

### Quran Android

Quran Android demonstrates the reliability of page-image rendering. This is a safe visual fallback architecture if glyph text rendering is too risky.

Tradeoffs:

- high asset size
- accessibility needs separate semantic layer
- highlight needs coordinate overlay

## Recommended Long-Term Source

Recommended source shortlist:

1. Quran Foundation / QCF v2 data if offline app redistribution is allowed.
2. QUL / Tarteel data if licensing and coordinate needs are better aligned.
3. Quran.com-style generated page images and glyph bounds as fallback.
4. Official QPC/King Fahd fonts only after explicit redistribution approval.

Do not choose a source based only on visual quality. The deciding factors should be:

- license clarity
- exact font/data version locking
- word-level metadata availability
- coordinate support
- automated integrity testing

## Recommended Internal Strategy

HIFZU should not expose external dataset structure directly to Flutter.

Instead:

```text
external source
→ converter
→ HIFZU internal schema
→ checksums
→ Flutter asset repository
→ Mushaf Renderer
```

This gives HIFZU:

- source independence
- easier future migration
- consistent tests
- stable app models
- safer licensing review

## Minimum Viable Dataset

For Phase 1 prototype:

- Juz Amma only
- page metadata
- line metadata
- word metadata
- glyph mapping
- optional coordinates for selected pages
- one locked font strategy

For production:

- all 604 pages
- all words mapped
- all glyph runs mapped
- coordinates for every word if live highlight is planned
- manifest and checksums

## Final Recommendation

Use Quran Foundation or QUL/Tarteel as primary research candidates, then convert into HIFZU's own internal schema.

Do not commit to a production source until licensing is verified in writing.

For the technical path, use hybrid glyph + coordinates:

- glyph/page-aware rendering for visual fidelity
- Unicode semantic layer for accessibility/search
- coordinates for highlight
- checksums for integrity
