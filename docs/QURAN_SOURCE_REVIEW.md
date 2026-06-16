# Quran Source Review

Date: 2026-06-14
Status: **Research only — no dataset, seeder, or schema changes were made in this review.** The dataset already implemented (`database/seeders/data/quran.json`, see [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md)) remains the active dataset pending approval of any change.

---

## 1. JAKIM-Approved Digital Quran Dataset — Availability

**Finding: No publicly downloadable/redistributable JAKIM Quran text dataset or API exists.**

- JAKIM's flagship Quran product is **Smart Quran**, described as "the first mobile Al-Quran application approved by the Al-Quran Printing Control and Licensing Board" (Lembaga Pengawalan dan Pelesenan Pencetakan Al-Quran, under the Ministry of Home Affairs, KDN), built under the **Printing of Quranic Text Act 1986 (Act 326)**. It was developed jointly by JAKIM, MCMC, and MOHA, with the app itself built by Madcat World Sdn Bhd.
- Smart Quran ships **Mushaf Madinah V2** Arabic text plus Malay/English translation (Tafsir Pimpinan Ar-Rahman) — but it is distributed only as a **closed mobile app** (App Store / Google Play), not as a downloadable text corpus, JSON dataset, or API.
- Checked **Malaysia's official open-data platform** (`data.gov.my` / `developer.data.gov.my`) — it provides government datasets generally, but **no Quran text dataset or JAKIM Quran API was found** in its catalog.
- No JAKIM GitHub, developer portal, or data-sharing agreement for Quran text was found.

**Conclusion:** there is currently **no JAKIM-issued dataset that HIFZU could legally obtain and import**, regardless of preference. Any "JAKIM-approved" status would have to come through an app-level certification process (Act 326 / LPPPQ), not a data import.

Sources:
- [Smart Quran — Portal Rasmi JAKIM](https://www.islam.gov.my/en/quran-hadith/smart-quran)
- [SMART QURAN APPLICATION — MOHA](https://www.moha.gov.my/utama/index.php/en/component/content/article/550-smart-quran-application?catid=158)
- [AUTHORITY OF DIGITAL MUSHAF USAGE IN MALAYSIA (IJCIET)](https://iaeme.com/MasterAdmin/Journal_uploads/IJCIET/VOLUME_10_ISSUE_3/IJCIET_10_03_332.pdf)
- [Malaysia's Official Open API — data.gov.my](https://developer.data.gov.my/)

---

## 2. Licensing & Redistribution Rights

### JAKIM / Smart Quran / Mushaf Malaysia
- No license terms for third-party reuse of the Arabic text or translation were found — the app is closed-source and distributed only via app stores. There is **no grant of rights to extract, redistribute, or bundle** this text in another application.
- **Act 326 (Printing of Quranic Text Act 1986)** governs the *printing/publishing* of the Quranic text within Malaysia and requires a permit from LPPPQ for printed Mushaf copies. Its application to a *mobile app displaying standard, already-published Uthmani text* is not clearly codified — Smart Quran's "first approved app" status appears to be a notable certification/endorsement rather than evidence that all Quran apps operating in Malaysia must obtain it (the App Store and Play Store host numerous Quran apps, including Tanzil/Quran.com-based ones, operating in Malaysia without this certification).

### Tanzil Quran Text Project (current source, via `api.alquran.cloud`)
- Licensed under **Creative Commons Attribution 3.0 (CC BY 3.0)**.
- Permitted: copy and distribute **verbatim** copies of the text, use in websites/apps, redistribution.
- Restricted: **the text itself must not be changed** ("CHANGING IT IS NOT ALLOWED").
- Required: clear attribution to the **Tanzil Project**, a link to `tanzil.net`, and reproduction of the copyright notice in files containing a substantial portion of the text.

**Implication for HIFZU's existing implementation:** the `text_uthmani` field values themselves must remain byte-for-byte as published by Tanzil. The Bismillah-prefix normalization performed during the previous import (stripping the embedded Bismillah from ayah 1 of surahs 2–8, 10–114) is a **structural/segmentation change** (where the Bismillah is *stored*, i.e. which row it belongs to), not a change to the **wording of the Arabic text** — no letters, diacritics, or characters were altered or removed from the Quran's content. This distinction should be documented, and an **attribution notice (Tanzil Project, link to tanzil.net)** should be added to the app/about screen and/or `docs/` before any public beta — **this is currently missing** and is a compliance gap under the CC BY 3.0 terms.

Sources:
- [Tanzil Text License](https://tanzil.net/docs/text_license)
- [Tanzil Download page](https://tanzil.net/download/)

---

## 3. Comparison: Mushaf Malaysia vs. Tanzil Uthmani

| | **Mushaf Malaysia (Mushaf Madinah V2, via Smart Quran)** | **Tanzil Uthmani (current source)** |
|---|---|---|
| Qira'ah | Hafs 'an Asim | Hafs 'an Asim |
| Rasm | Rasm 'Uthmani | Rasm 'Uthmani |
| Base lineage | Madinah Mushaf (King Fahd Quran Printing Complex) "V2" edition | Verified against King Fahd Quran Printing Complex Uthmani text and other classical sources |
| Distribution | Closed app only, no text export | Plain text / JSON, CC BY 3.0, openly downloadable |
| Presentation extras | Malaysian-style waqf marks, dabt (vocalization) conventions, page layout matching the printed Mushaf Malaysia | Tanzil-standard dabt/vocalization and waqf marks (Tanzil's own house style) |
| Suitable for redistribution in an app's database | No (no license, no export) | Yes (CC BY 3.0, verbatim) |

**Key finding:** both texts represent the **same underlying Quranic content** — Hafs 'an Asim, rasm 'Uthmani, ultimately tracing to the same Madinah-lineage Uthmani text. Academic literature on "Mushaf Malaysia" describes its differences from other Mushaf editions (e.g. the Indo-Pak "Majeedi" Mushaf) as differences in **dabt (vocalization/orthographic convention)**, **waqf symbol style**, and **page/line layout** — not differences in the consonantal text (rasm) or the wording of the ayat. For a Hafazan/Murajaah app where ayat are stored as discrete text fields (not rendered as a paginated Mushaf image), these presentation-layer differences are **not material** — the memorized wording is the same.

Sources:
- [Clarifying The Misconception in Differentiating between Manuscripts of Rasm 'Uthmani and Imla'i — QURANICA](https://ejournal.um.edu.my/index.php/quranica/article/view/12106)
- [Dabt Mushaf Uthmani: Perkembangan, Permasalahan dan Kaitannya — Jurnal Usuluddin](https://ejournal.um.edu.my/index.php/JUD/article/view/4214)

---

## 4. Recommendation

**Retain the already-implemented Tanzil-sourced Uthmani dataset (`database/seeders/data/quran.json`, via `api.alquran.cloud`'s `quran-uthmani` edition) for HIFZU Beta.** Rationale:

1. It is the **only option of the two with an actual, checkable license** permitting redistribution (CC BY 3.0) — JAKIM's Mushaf Malaysia text has no available license or export path at all.
2. The **textual content is equivalent** for memorization purposes — both trace to the same Hafs 'an Asim / rasm 'Uthmani / Madinah-lineage tradition; the differences are presentation conventions that don't affect what a student memorizes or how Hafazan/Murajaah sessions validate ayah ranges.
3. It is **already implemented, seeded, and verified** (114/114 surahs, 6,236/6,236 ayahs — see [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md)). Re-importing from a different source now would re-introduce risk (re-running the Bismillah-normalization, audio-URL mapping, etc.) for no textual benefit.

**Required follow-up action (compliance, not a re-import):**
- Add a **Tanzil Project attribution notice** (text + link to `https://tanzil.net`) somewhere user-visible in the app (e.g. an "About / Sources" screen) and/or in repo documentation, to satisfy the CC BY 3.0 attribution requirement. This is a small, additive change and does not touch the dataset itself.

**Recommended before any wider/public launch in Malaysia (not blocking for the 10–30 user beta):**
- Engage JAKIM / LPPPQ (Lembaga Pengawalan dan Pelesenan Pencetakan Al-Quran) informally to confirm whether an educational, non-commercial Hafazan app displaying standard Uthmani text (with attribution) requires Act 326 certification, and whether pursuing **Smart Quran / Mushaf Malaysia endorsement** is desirable as a future differentiator/partnership — this would be a separate, optional initiative and not a prerequisite for the current dataset to function correctly.
- If/when such a partnership materializes and a licensable Mushaf Malaysia text export becomes available, re-evaluate a swap — the `FullQuranSeeder` design (single JSON file → `updateOrCreate`) makes a future source swap mechanically straightforward without touching Mission/Hafazan/Murajaah/Dashboard/Student Account modules.

---

## 5. Decision / Next Steps

- **No dataset, seeder, schema, or model changes were made** as part of this review.
- The current dataset (Tanzil-sourced, 114 surahs / 6,236 ayahs, already migrated and tested per [QURAN_DATASET_AUDIT.md](QURAN_DATASET_AUDIT.md)) remains in place.
- Awaiting approval on:
  1. Confirmation to keep the current Tanzil-based dataset for Beta.
  2. Approval to add the small Tanzil attribution notice (CC BY 3.0 compliance item).
  3. Whether to pursue the optional JAKIM/LPPPQ engagement track post-beta.
