# Quran Normalization Fix Report — Surah 95:1 & 97:1 Bismillah Variant

Date: 2026-06-14
Scope: investigation of the anomaly flagged in [QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md) §4 (Surah 95 Ayah 1 and Surah 97 Ayah 1 retaining an embedded Bismillah).
Status: **Investigation only. No data, seeder, schema, or model changes were made. `quran.json` is unchanged (SHA256 `0ad9092bc36d7adac65439936f821e06a272e80d429534d051022d2cf8acd346`, identical to before this investigation).**

---

## 1. Question to Answer

The previous audit flagged that Surah 95 (Al-Tin) Ayah 1 and Surah 97 (Al-Qadr) Ayah 1 still begin with `بِّسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ` — i.e. the Bismillah-stripping normalization (applied to the other 110 surahs' Ayah 1) did not fire for these two. The task was to determine whether this is:

- (a) an **actual text difference** (the source genuinely contains different text here), or
- (b) a **Unicode representation/composition difference** (same semantic text, different code points), or
- (c) a **normalization bug only** (our script's pattern-matching is wrong and the underlying text is fine/strippable).

---

## 2. Investigation

### 2.1 Unicode composition test

The 38-character prefix of Surah 95:1 / 97:1 was compared against the `BISMILLAH` reference string (Surah 1:1, `بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ`) under all four standard normalization forms:

| Form | 95:1/97:1 prefix == Surah 1:1 Bismillah? |
|---|---|
| NFC | ❌ False |
| NFD | ❌ False |
| NFKC | ❌ False |
| NFKD | ❌ False |

Codepoint inspection shows the difference is not a reordering or alternate-encoding of the same marks — Surah 95/97's prefix contains an **additional ARABIC SHADDA (U+0651)** immediately after the initial ب (BEH), which Surah 1's Bismillah does not have:

```
Surah 1:1   prefix: ب (U+0628) + KASRA (U+0650) + س ...      → "بِسْمِ"
Surah 95/97 prefix: ب (U+0628) + SHADDA (U+0651) + KASRA (U+0650) + س ... → "بِّسْمِ"
```

**Conclusion of 2.1: this is not a Unicode-composition/normalization-form issue.** No normalization form makes these strings equal — one genuinely contains one more character than the other.

### 2.2 Comparison against the canonical Tanzil source

To rule out an AlQuran.Cloud-specific artifact, the Tanzil Project's own `quran-uthmani.txt` was obtained from an independent direct mirror of the Tanzil text distribution ([nuqayah/quran-text](https://github.com/nuqayah/quran-text), `quran-uthmani.txt`, 6,236 lines = 6,236 ayahs in standard order). The relevant lines (by global ayah index, 1:1 = line 1, 95:1 = line 6099, 97:1 = line 6126, verified via our dataset's `global_number`):

| Ayah | Tanzil `quran-uthmani.txt` (canonical source) — start of line |
|---|---|
| 1:1 | `بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ` |
| 95:1 | `بِّسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ وَٱلتِّینِ وَٱلزَّیۡتُونِ` |
| 97:1 | `بِّسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِیمِ إِنَّاۤ أَنزَلۡنَـٰهُ فِی لَیۡلَةِ ٱلۡقَدۡرِ` |

(Note: this particular Tanzil mirror uses a slightly different vowel/yeh encoding style than AlQuran.Cloud's `quran-uthmani` edition — e.g. `ۡ` vs `ْ`, `ی` vs `ي` — this is a separate, known encoding-style difference between Tanzil distributions, already discussed for Quran.com in §1.3 of the verification report, and is **not** the subject of this investigation.)

**The shadda is present in the canonical Tanzil source itself**, independent of AlQuran.Cloud: `بِّسۡمِ` (extra SHADDA after ب) for 95:1 and 97:1, vs. `بِسۡمِ` (no shadda) for 1:1. This rules out (b)/(c) — it is not an artifact introduced by AlQuran.Cloud or by our seeder/normalization script.

### 2.3 Why does Tanzil's text do this? (Tajweed explanation)

This is consistent with a well-known feature of Uthmani Mushaf orthography: **idgham (consonant assimilation) marking between consecutive surahs**. When a surah's final letter and the following surah's Bismillah both begin with the same letter, continuous recitation assimilates the two into one doubled (shadda) consonant, and some Mushaf editions (including Tanzil's Uthmani text) mark this with a shadda on the Bismillah's first letter:

- Surah 94 (Al-Inshirah) ends: `...فَٱرْغَب` — ends in **ب**. Surah 95's Bismillah begins with **ب** → `بِّسْمِ` (doubled/assimilated).
- Surah 96 (Al-Alaq) ends: `...وَٱقْتَرِب ۩` — ends in **ب**. Surah 97's Bismillah begins with **ب** → `بِّسْمِ` (doubled/assimilated).

Both surrounding-surah endings were verified directly in our dataset (§ below) and both end in `ب`, matching this pattern exactly for both flagged ayahs and no others.

---

## 3. Classification

| Possibility | Verdict |
|---|---|
| (a) Actual text difference present in canonical source | **Yes** — confirmed against an independent Tanzil mirror, with a coherent Tajweed (idgham) explanation |
| (b) Unicode representation/composition difference only | **No** — fails under all 4 normalization forms; an extra character is genuinely present |
| (c) Normalization bug only (text is fine, our script's pattern is wrong) | **No** — the *text* is correct and verbatim-Tanzil; our script's single fixed `BISMILLAH` pattern simply doesn't (and per Tanzil's own text, *shouldn't*) match these two intentionally-different Bismillah spellings |

**This is an authentic, intentional textual variant present in the canonical Tanzil Uthmani source — not a defect in our dataset, not a Unicode artifact, and not a fixable "bug."**

---

## 4. Action Taken

**None.** Per the task's own condition ("if the text is semantically identical and only differs by Unicode composition: normalize it") — that condition is **not met**, so:

- `quran.json` was **not modified**.
- No re-seed, no checksum regeneration, no re-run of `php artisan test` was required (nothing changed). For completeness, `SHA256(database/seeders/data/quran.json)` was re-verified and remains **`0ad9092bc36d7adac65439936f821e06a272e80d429534d051022d2cf8acd346`**, identical to the value recorded in [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md) and [QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md).
- **No other ayah was inspected for modification** — this investigation was scoped exclusively to 95:1 and 97:1, as instructed.

Stripping the shadda (to force-match the Surah 1 Bismillah pattern) would **alter the canonical Tanzil text**, which:
1. Violates Tanzil's CC BY 3.0 term that "changing it is not allowed" for verbatim redistribution.
2. Would remove a textually/Tajweed-meaningful character that is correctly present in the source.

Conversely, stripping `بِّسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ` (the full Bismillah-with-shadda) as a *segmentation* operation — consistent with what was done for the other 110 surahs — would be a **defensible follow-up** (it only affects *where* the Bismillah text is stored/displayed, not the wording), but is **out of scope here** since it constitutes a data change and was not requested as part of this audit.

---

## 5. Correction to Previous Characterization

[QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md) §4 and §7 characterized this as a "data-quality issue" / "unexplained diff" / "anomaly... isolated structural inconsistency" requiring a "follow-up fix." Based on this investigation, that characterization should be **revised**:

- It is **not a data-quality defect** — the text is verbatim-correct per the canonical Tanzil source.
- It **is** a genuine **segmentation inconsistency** relative to the other 110 surahs (110 surahs have Bismillah split into its own leading-text removal; surahs 95/97 do not), caused by those two surahs using a textually-distinct (shadda-doubled) Bismillah spelling that the original normalization pattern (derived only from Surah 1) does not match.
- Whether to also segment surahs 95/97's Bismillah for UI/display consistency is a **product decision**, not a data-correctness bug — and if pursued, must preserve the shadda-doubled spelling verbatim in whatever field/representation stores it.

---

## 6. Recommendation

1. **Leave `database/seeders/data/quran.json` unchanged.** Surahs 95:1 and 97:1 contain correct, verbatim, canonical Tanzil Uthmani text.
2. If a future product requirement needs the Bismillah visually/structurally separated for *all* 112 applicable surahs (e.g. a "Bismillah header" UI element for Hafazan), implement it as a **presentation-layer** special case for surahs 95 and 97 (matching the shadda-doubled prefix `بِّسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ` specifically for these two), rather than mutating the stored `text_uthmani`. This is optional and not required for Beta.
3. Update the "Open issue" row in [QURAN_VERIFICATION_REPORT.md](QURAN_VERIFICATION_REPORT.md) §7 to reflect that this was investigated and resolved as "verified canonical textual variant, no fix needed" (cross-reference this report) rather than an outstanding defect.

---

## 7. Verification

| Check | Result |
|---|---|
| `quran.json` modified? | No |
| `SHA256(quran.json)` unchanged? | ✅ `0ad9092bc36d7adac65439936f821e06a272e80d429534d051022d2cf8acd346` |
| Any other ayah inspected/changed? | No — scope limited to 95:1 and 97:1 |
| Root cause | Genuine textual variant (idgham shadda) in canonical Tanzil Uthmani source, confirmed against an independent Tanzil mirror |
| Test suite | Unaffected (no changes made); 50/50 passing per prior audits |
