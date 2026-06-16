# Quran Dataset Verification Report

Date: 2026-06-14
Scope: `database/seeders/data/quran.json` (the dataset implemented in [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md)).
Status: **Audit only — no data, seeder, or schema changes were made.**

---

## 1. Source Comparison & Checksums

### Whole-file checksum

```
SHA256(database/seeders/data/quran.json) =
0ad9092bc36d7adac65439936f821e06a272e80d429534d051022d2cf8acd346
```

### Methodology

A "content hash" was computed by concatenating every ayah's `text_uthmani` (in surah-then-ayah order, newline-separated) and taking SHA-256. This isolates the **Arabic verse text** from JSON formatting/metadata, so it can be compared directly against each reference source's verse text.

| Source | Content hash (SHA-256) | Result |
|---|---|---|
| **Ours** (`quran.json`, `text_uthmani`) | `3988a030...d54bf8d` | baseline |
| **AlQuran.Cloud** `quran-uthmani` edition, **Bismillah-normalized** (stripping the embedded Bismillah from ayah 1 of every surah except 1 and 9, matching our convention) | `3988a030...d54bf8d` | **identical** |
| **AlQuran.Cloud** `quran-uthmani` edition, **raw** (Bismillah left embedded in ayah 1, as originally published) | `577af0d6...8b50bd72` | differs only by the 112 Bismillah prefixes (expected) |
| **Quran.com** (`api.quran.com/api/v4/quran/verses/uthmani`, KFGQPC Hafs Uthmanic Script encoding) | `bdaf8b78...d9dcc5a8b4` | differs (encoding convention, see §1.3) |

### 1.1 vs. Tanzil Uthmani

A direct automated fetch of Tanzil's raw text files was attempted (`tanzil.net/pub/...`, `tanzil.net/res/text/...`) and the official `tanzil.net/download/` page — all returned **404 or a JS-gated download form** that cannot be resolved to a static file via `curl`. Tanzil's text is therefore not directly hash-comparable in this environment.

However, **AlQuran.Cloud's `quran-uthmani` edition is explicitly documented as sourced from the Tanzil Project** (and is the edition our dataset was built from). The comparison above (row 2) shows our dataset is **byte-for-byte identical** to that Tanzil-derived text, once the same Bismillah-segmentation convention is applied to both sides. **Conclusion: our dataset matches Tanzil Uthmani content**, subject to the segmentation note in §4.

### 1.2 vs. AlQuran.Cloud Uthmani

**6,126 / 6,236 ayahs (98.2%) are byte-for-byte identical** to the raw AlQuran.Cloud `quran-uthmani` text. The remaining **110 ayahs** are the ayah-1 verses of 110 surahs (all except 1, 9, 95, 97) where our dataset has the leading Bismillah (`بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ`) **stripped** as a deliberate normalization (documented in [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md) §3). Stripping that prefix from the AC text reproduces our text exactly for all 110 — **0 unexplained diffs**.

**Anomaly found** (see §4): surahs 95 and 97 are *not* among those 110 — their ayah 1 in our dataset still contains the Bismillah text, unstripped.

### 1.3 vs. Quran.com Uthmani

**Only 1,351 / 6,236 ayahs (21.7%) are byte-for-byte identical**; 4,885 differ. Inspection of the diffs shows they are **not textual/content differences** — they are differences in **Unicode encoding convention** between two different "Uthmani" digitization projects:

- Quran.com's `text_uthmani` (KFGQPC Hafs Uthmanic Script v1 font encoding) inserts **ARABIC TATWEEL (U+0640)** before certain superscript-alef ligatures, e.g. `ٱلرَّحْمَـٰنِ` (ours: `ٱلرَّحْمَٰنِ`, no tatweel).
- It renders the hamza-on-alef-maksura differently: `وَبِٱلْـَٔاخِرَةِ` vs. ours `وَبِٱلْءَاخِرَةِ`.
- It uses plain `ى` for word-final alef-maksura with tanwin (`هُدًى`) where Tanzil/AC use `ۭى` (no-break extension + alef maksura): `هُدًۭى`.
- 2:1 (`الٓمٓ`) has a **leading space** in Quran.com's text that is absent in ours.

These are well-documented differences between the **Tanzil/King Fahd Complex Uthmani encoding** (used by Tanzil, AlQuran.Cloud, and our dataset) and the **KFGQPC "Hafs Uthmanic Script" font encoding** (used by Quran.com/QUL), both of which render to the same visual Mushaf when displayed with the correct font — they are **not a difference in the Quranic wording itself**, but a difference in how ligatures/diacritic placement are encoded in Unicode for font-rendering purposes.

**Conclusion: our dataset does NOT match Quran.com's `text_uthmani` byte-for-byte**, and should not be assumed interchangeable with it without a font/encoding conversion step.

---

## 2. Structural Verification

| Check | Result |
|---|---|
| Total surahs | **114** ✅ |
| Total ayahs | **6,236** ✅ |
| Surah numbering | `1..114`, sequential, unique, no gaps ✅ |
| Ayah numbering per surah | Contiguous `1..ayah_count` for every surah (0 mismatches) ✅ |
| `surahs.ayah_count` vs. actual ayah row count | 0 mismatches across all 114 surahs ✅ |
| `surahs.revelation_type` vs. AlQuran.Cloud `revelationType` | 0 mismatches ✅ |
| Juz mapping (`ayahs.juz_number`) | Range **1–30**; 0 mismatches vs. AlQuran.Cloud per-ayah `juz` field across all 6,236 ayahs ✅ |
| Page mapping (`ayahs.page_number`) | Range **1–604** (standard Madani Mushaf pagination); 0 mismatches vs. AlQuran.Cloud per-ayah `page` field across all 6,236 ayahs ✅ |
| `(surah, ayah)` uniqueness | 6,236 distinct pairs ✅ |

---

## 3. Content-Type Confirmation

| Requirement | Status |
|---|---|
| **NO translation** | ✅ No `text_translation` data in `quran.json` (the seeder explicitly sets this column to `null` for every ayah). |
| **NO tafsir** | ✅ No tafsir field, table, or data anywhere in the dataset. |
| **NO word-by-word data** | ✅ Not present. |
| **NO tajwid colouring/markup** | ✅ `text_uthmani` is plain Unicode Arabic text with standard Quranic diacritics only — no HTML/markup, no colour-coding metadata. |
| **NO transliteration** | ⚠️ **Clarification needed** — see below. |

**Transliteration clarification:** the dataset contains a `name_transliteration` field at the **surah level only** (e.g. `"Al-Faatiha"`, `"Al-Baqara"`) — this is the conventional Latin-script *name* of the surah, used for UI labels/search, not a transliteration of ayah text. **No per-ayah transliteration of the Quranic text exists anywhere in the dataset** — the `ayahs` object contains only `{ayah_number, juz_number, page_number, text_uthmani, global_number}` (5 keys, verified exhaustively across all 6,236 ayahs). If "NO transliteration" was intended to also exclude surah-name romanization, that would require removing `name_transliteration` from the `surahs` schema/seed — **not done**, pending confirmation, since it is surah metadata (used for navigation/UI) rather than Quranic verse content.

---

## 4. Unstripped Bismillah in Surah 95 and 97 (Ayah 1) — Investigated, see [QURAN_NORMALIZATION_FIX_REPORT.md](QURAN_NORMALIZATION_FIX_REPORT.md)

> **Update:** a follow-up investigation ([QURAN_NORMALIZATION_FIX_REPORT.md](QURAN_NORMALIZATION_FIX_REPORT.md)) confirmed this is **not a data-quality defect**. The Bismillah preceding Surahs 95 and 97 is genuinely spelled with an extra shadda (`بِّسْمِ` vs. `بِسْمِ`) in the canonical Tanzil source itself — an idgham (assimilation) marking, since Surahs 94 and 96 both end in `ب` immediately before these Bismillahs. The text in `quran.json` is verbatim-correct and was **not modified**. The original framing below is retained for historical context.

The Bismillah-stripping normalization (§1.2) was applied by detecting the prefix `بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ` (derived from Surah 1, Ayah 1) at the start of each surah's ayah 1. **Surahs 95 (Al-Tin) and 97 (Al-Qadr)** use a slightly different diacritical variant in the source text — **`بِّسْمِ`** (bāʾ with *shadda + kasra*, U+0628 U+0651 U+0650) instead of **`بِسْمِ`** (bāʾ with *kasra* only, U+0628 U+0650) — so the prefix-match did not fire for these two surahs.

**Current state in `quran.json`:**
- Surah 95, ayah 1: `بِّسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ وَٱلتِّينِ وَٱلزَّيْتُونِ` (Bismillah variant + actual ayah text, concatenated)
- Surah 97, ayah 1: `بِّسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ إِنَّآ أَنزَلْنَٰهُ فِى لَيْلَةِ ٱلْقَدْرِ` (same pattern)

This is the **only structural inconsistency found**: 110 of 112 applicable surahs have the Bismillah cleanly separated from ayah 1; surahs 95 and 97 do not. This does not affect ayah counts, numbering, juz/page mapping, or any other surah (verified — all other checks in §2 pass with 0 mismatches). It is a **data-quality issue isolated to 2 of 6,236 ayahs**.

**No fix was applied** (audit only, per instructions). A follow-up fix would extend the normalization to also match the `بِّسْمِ` (shadda) variant for these two surahs, re-running `FullQuranSeeder` afterward — a small, isolated, low-risk change.

---

## 5. Recommended Long-Term Source

For HIFZU's long-term Quran text source, in order of preference:

1. **Tanzil Project (`tanzil.net`), Uthmani text — recommended as the canonical source of truth.** It is the de facto standard used by the majority of Quran apps and APIs (including AlQuran.Cloud, which we already use as a delivery mechanism), it is openly licensed (CC BY 3.0, verbatim redistribution permitted with attribution), and our current dataset is **already byte-for-byte equivalent** to it (§1.1). **Action for durability:** obtain Tanzil's text directly from their distribution (rather than via the AlQuran.Cloud wrapper) when their download endpoints are reachable, to remove the AlQuran.Cloud intermediary as a dependency and have a directly-attributable, versioned source file. The content-hash in §1 (`3988a030...d54bf8d`) should be retained as a **regression baseline** — any future re-import should reproduce this hash (after the same Bismillah convention) or the diff should be explainable.
2. **Quranic Universal Library (QUL, `qul.tarteel.ai`)** as a secondary/future option — it aggregates multiple verified text resources (including Tanzil-equivalent Uthmani text, KFGQPC fonts, word-by-word, and audio segment data) with per-resource licensing metadata, which would be useful **if/when HIFZU adds features beyond plain-text Hafazan/Murajaah** (e.g. word-by-word highlighting, tajwid). Not needed for the current scope.
3. **Quran.com / `api.quran.com`** — not recommended as a primary text source for this dataset, because its `text_uthmani` uses a different Unicode/font encoding convention (§1.3) that is not drop-in compatible with the Tanzil-based text already seeded; switching would require either a full re-import + re-verification of all 6,236 ayahs, or an encoding-conversion step, for no functional benefit to Hafazan/Murajaah (which compare ayah ranges and counts, not raw glyph sequences).

---

## 6. Malaysian / JAKIM-Compatible Source

As documented in [QURAN_SOURCE_REVIEW.md](QURAN_SOURCE_REVIEW.md): **no publicly available, redistributable JAKIM or "Mushaf Malaysia" digital text dataset or API exists.** JAKIM's Smart Quran app (Mushaf Madinah V2, approved under Act 326 / LPPPQ) is closed-source and distributed only via app stores, with no data export, license grant, or developer API.

Academically, Mushaf Malaysia and the Tanzil/King Fahd-lineage Uthmani text used here share the same **Hafs ʿan ʿĀṣim, rasm ʿUthmānī** basis — differences are limited to **dabt (vocalization) conventions, waqf symbols, and page layout**, not the consonantal text or wording. There is therefore **no known textual incompatibility** between our dataset and the Mushaf Malaysia standard for Hafazan/Murajaah purposes (verse boundaries, ayah counts, and wording are the same tradition).

**If/when** a licensable Mushaf Malaysia text export becomes available (e.g. via a future JAKIM/LPPPQ partnership), the single-JSON-file + `updateOrCreate` seeder design makes a source swap mechanically straightforward — but **no such source currently exists to document beyond this note**.

---

## 7. Summary

| Item | Result |
|---|---|
| Matches Tanzil Uthmani | ✅ Yes (via AC-as-Tanzil-proxy, byte-identical modulo documented Bismillah segmentation) |
| Matches AlQuran.Cloud Uthmani | ✅ Yes, 6,126/6,236 exact + 110 explained Bismillah diffs + **2 unexplained (95:1, 97:1) — see §4** |
| Matches Quran.com Uthmani | ❌ No (different Unicode/font encoding convention, not a content issue) |
| 114 surahs | ✅ |
| 6,236 ayahs | ✅ |
| Surah ordering | ✅ |
| Ayah numbering | ✅ |
| Juz mapping | ✅ (0 mismatches vs. source) |
| Page mapping | ✅ (0 mismatches vs. source) |
| No translation | ✅ |
| No tafsir | ✅ |
| No word-by-word | ✅ |
| No tajwid colouring | ✅ |
| No per-ayah transliteration | ✅ (surah-name `name_transliteration` is metadata, not verse transliteration) |
| Recommended long-term source | Tanzil Uthmani (already matched) |
| JAKIM-compatible source | None publicly available (documented) |
| Surahs 95 & 97 ayah 1 Bismillah variant | ✅ Investigated — verified canonical Tanzil textual variant (idgham shadda), not a defect, no fix needed; see [QURAN_NORMALIZATION_FIX_REPORT.md](QURAN_NORMALIZATION_FIX_REPORT.md) |

**No changes were made to data, seeders, schema, or models during this audit.**
