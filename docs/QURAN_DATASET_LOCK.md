# Quran Dataset Lock

Date locked: 2026-06-14
Status: **LOCKED — `database/seeders/data/quran.json` is immutable production data.**

This document is the single point of reference for the Quran dataset's provenance, verification, and known characteristics. Any change to `database/seeders/data/quran.json`, `database/seeders/FullQuranSeeder.php`, or the `surahs`/`ayahs` schema requires explicit documented approval per §6 below.

---

## 1. Source of Truth

- **File:** `database/seeders/data/quran.json`
- **Content:** 114 surahs, 6,236 ayahs, Arabic Uthmani script only (`text_uthmani`). No translation, tafsir, word-by-word data, or tajwid colouring.
- **Origin:** Tanzil Project Uthmani text, obtained via AlQuran.Cloud's `quran-uthmani` edition (`api.alquran.cloud/v1/quran/quran-uthmani`), which is explicitly sourced from and distributed under the same terms as Tanzil.
- **License:** Creative Commons Attribution 3.0 (Tanzil). Verbatim redistribution permitted with attribution to the Tanzil Project and a link to `tanzil.net`. **The underlying Arabic wording must not be altered.**
- **One deliberate transformation applied at import:** the embedded Bismillah prefix (`بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ`) was segmented out of ayah 1 for all surahs except Surah 1 (where it *is* ayah 1) and Surah 9 (which has none) — matching the convention already used by the prior `SprintOneQuranSeeder`. This is a *segmentation* (where the text is stored), not a *wording* change — no characters were removed from the Quran's content.
- **Seeder:** `database/seeders/FullQuranSeeder.php` — idempotent (`updateOrCreate` on `surah_number` / `(surah_id, ayah_number)`), transaction-wrapped, sets `text_translation = null` and derives `audio_url` from `global_number` via `config('hifzu.quran_audio')`.

Full provenance and import details: [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md), [QURAN_SOURCE_REVIEW.md](QURAN_SOURCE_REVIEW.md).

---

## 2. Verification Process

The dataset was verified through three independent passes, all documented and reproducible:

1. **[QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md)** — initial import verification: 114/114 surahs, 6,236/6,236 ayahs, `SUM(ayah_count) == 6236`, 0 non-null `text_translation`, juz range 1–30, page range 1–604, surah_number range 1–114, 6,236 distinct `(surah, ayah)` pairs, idempotency confirmed via re-seed, full test suite (50/50) unaffected.
2. **[QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md)** — checksum/hash comparison against AlQuran.Cloud (Tanzil-derived) and Quran.com Uthmani; structural verification of surah ordering, ayah numbering, juz mapping, and page mapping (0 mismatches vs. source); content-type confirmation (no translation/tafsir/word-by-word/tajwid/per-ayah transliteration).
3. **[QURAN_SPOT_AUDIT.md](QURAN_SPOT_AUDIT.md)** — random sample of 20 surahs × (first/middle/last ayah) = 60 checkpoints, cross-checked against both Tanzil Uthmani and Quran.com Uthmani by `surah:ayah` key. 0 unexplained mismatches.

**Reproducing verification:**
```bash
php artisan migrate:fresh --seed   # rebuilds DB from quran.json via FullQuranSeeder
php artisan test                   # 50/50 must pass, unaffected by Quran data
shasum -a 256 database/seeders/data/quran.json   # must match §4
```

---

## 3. Known Canonical Variants

These are **expected, investigated, and documented** characteristics of the dataset — not defects:

| Item | Description | Reference |
|---|---|---|
| **Bismillah segmentation** | Ayah 1 of 110 surahs (all except 1, 9, 95, 97) has the Bismillah stored separately from the ayah text, per the import normalization. | [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md) §3 |
| **Surah 95 & 97, Ayah 1 — unsegmented Bismillah variant** | These two ayahs retain an embedded Bismillah spelled `بِّسْمِ` (with an extra shadda — `ARABIC SHADDA U+0651`), vs. the standard `بِسْمِ`. Confirmed present in the canonical Tanzil `quran-uthmani.txt` itself (independent mirror checked), representing an **idgham (assimilation)** marking because Surahs 94 and 96 both end in `ب` immediately before these Bismillahs. **Verbatim-correct, not a bug — do not strip or "fix."** | [QURAN_NORMALIZATION_FIX_REPORT.md](QURAN_NORMALIZATION_FIX_REPORT.md) |
| **Quran.com encoding divergence** | `text_uthmani` does **not** byte-match Quran.com's `api.quran.com` Uthmani text (different KFGQPC font/tatweel encoding convention: tatweel before superscript alef, different hamza placement, leading spaces). Same wording (verified via consonant-skeleton comparison), different Unicode encoding — **not interchangeable without conversion**, and no conversion is planned. | [QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md) §1.3 |
| **`name_transliteration` is surah-level metadata** | e.g. `"Al-Faatiha"` — a UI/navigation label for the surah name, not a transliteration of verse text. No per-ayah transliteration exists anywhere in the dataset. | [QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md) §3 |
| **No JAKIM/Mushaf Malaysia source available** | No publicly redistributable JAKIM Quran dataset or API exists. Mushaf Malaysia (Smart Quran, Mushaf Madinah V2) shares the same Hafs ʿan ʿĀṣim / rasm ʿUthmānī basis as this dataset — no known textual incompatibility for Hafazan/Murajaah purposes. | [QURAN_SOURCE_REVIEW.md](QURAN_SOURCE_REVIEW.md) |

---

## 4. Dataset Checksum

```
SHA256(database/seeders/data/quran.json) =
0ad9092bc36d7adac65439936f821e06a272e80d429534d051022d2cf8acd346
```

Content-hash (SHA-256 of all 6,236 `text_uthmani` values, concatenated newline-separated, in surah/ayah order):
```
3988a03007b61210c608b3e4940006ccc4579bff86c6c34af0f3cfd28d54bf8d
```

This content-hash is **identical** to the equivalent hash of the AlQuran.Cloud/Tanzil source text (after applying the same Bismillah-segmentation convention to both) — see [QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md) §1. Any future re-derivation of this dataset from the same source should reproduce these hashes, or the diff must be explained and documented before merge.

---

## 5. Acceptance Criteria

This dataset is considered **valid and locked** as long as all of the following hold. Any change must re-verify all of these:

- [ ] 114 surahs, numbered 1–114, sequential, no gaps.
- [ ] 6,236 ayahs total; `SUM(surahs.ayah_count) == 6236`.
- [ ] Ayah numbering contiguous `1..ayah_count` per surah.
- [ ] `(surah_id, ayah_number)` unique across all 6,236 ayahs.
- [ ] `juz_number` range 1–30; `page_number` range 1–604; both match the source dataset per-ayah (0 mismatches).
- [ ] `text_translation` is `NULL` for all ayahs (Arabic-only).
- [ ] No tafsir, word-by-word, or tajwid-colouring fields/data anywhere in the schema or dataset.
- [ ] `text_uthmani` content-hash matches §4, OR any diff is documented with a rationale and a new report under `docs/`.
- [ ] `php artisan migrate:fresh --seed` completes without error; re-running the seeder is idempotent (no row duplication, counts unchanged).
- [ ] `php artisan test` — all existing tests pass unchanged (Mission, Hafazan, Murajaah, BankHafazan, Dashboard, Student Account modules untouched).

---

## 6. Change Policy

`database/seeders/data/quran.json`, `database/seeders/FullQuranSeeder.php`, and the `surahs`/`ayahs` migrations are **locked**. Any future change (re-import from a different source, correction of a variant, schema modification, addition of translation/tafsir/etc.) requires:

1. A written rationale documenting **why** the locked dataset is insufficient.
2. A new audit report under `docs/` following the format of the existing Quran audit reports (source comparison, checksum, structural verification, test results).
3. Explicit approval before merge — this lock exists specifically to prevent silent/undocumented changes to production Quran content.

---

## 7. Document Index

| Report | Purpose |
|---|---|
| [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md) | Initial full-dataset import & verification |
| [QURAN_SOURCE_REVIEW.md](QURAN_SOURCE_REVIEW.md) | Source/licensing review (Tanzil vs. JAKIM/Mushaf Malaysia) |
| [QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md) | Checksum & structural verification vs. Tanzil/AlQuran.Cloud/Quran.com |
| [QURAN_NORMALIZATION_FIX_REPORT.md](QURAN_NORMALIZATION_FIX_REPORT.md) | Investigation of Surah 95/97 Bismillah variant |
| [QURAN_SPOT_AUDIT.md](QURAN_SPOT_AUDIT.md) | Random 20-surah / 60-checkpoint spot audit |
| **QURAN_DATASET_LOCK.md** (this file) | Lock declaration & change policy |
