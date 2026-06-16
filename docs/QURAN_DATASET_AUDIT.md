# Quran Dataset Audit & Implementation

Date: 2026-06-14
Scope: `surahs` / `ayahs` tables and their seed data only. No other module was modified.

---

## 1. Schema Review

### `surahs` table (`2026_06_14_000003_create_surahs_table.php`)

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `surah_number` | unsigned smallint, unique | 1–114 |
| `name_arabic` | string | |
| `name_transliteration` | string | |
| `name_translation` | string, nullable | |
| `revelation_type` | string(20) | `meccan` / `medinan` |
| `ayah_count` | unsigned smallint | |
| `juz_start` | unsigned smallint, nullable | |
| `created_by` / `updated_by` / `deleted_by` | uuid FK → users, nullable | |
| timestamps + soft deletes | | |

### `ayahs` table (`2026_06_14_000004_create_ayahs_table.php`)

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `surah_id` | uuid FK → surahs, restrict on delete | |
| `ayah_number` | unsigned smallint | |
| `juz_number` | unsigned smallint | |
| `page_number` | unsigned smallint, nullable | |
| `text_uthmani` | text | |
| `text_translation` | text, nullable | |
| `audio_url` | text, nullable | |
| `created_by` / `updated_by` / `deleted_by` | uuid FK → users, nullable | |
| timestamps + soft deletes | | |
| Unique: `(surah_id, ayah_number)` | | |
| Index: `(juz_number, ayah_number)`, `page_number`, `deleted_at` | | |

**No schema changes were made.** The existing columns were already sufficient for a full, Arabic-only dataset — `text_translation` simply remains `NULL` (it was already nullable).

### Models

- `App\Modules\Hafazan\Infrastructure\Models\Surah` — `$guarded = []`, `HasUuids`, `SoftDeletes`, `hasMany(Ayah::class)`.
- `App\Modules\Hafazan\Infrastructure\Models\Ayah` — `$guarded = []`, `HasUuids`, `SoftDeletes`, `belongsTo(Surah::class)`.

Both unchanged. `AyahResource`/`SurahResource` already serialize `text_translation` as a nullable field, so a dataset with `text_translation = null` for every ayah requires **zero presentation-layer changes**.

### Previous Seeder

`database/seeders/SprintOneQuranSeeder.php` (now removed) hardcoded **3 surahs** (112 Al-Ikhlas, 113 Al-Falaq, 114 An-Nas — 15 ayahs total) as inline PHP arrays, with `juz_number` hardcoded to `30` for every ayah and English translations included.

---

## 2. Pre-Implementation Status (verified before changes)

- `Surah::count()` → **0** (table empty until a seeder runs)
- `Ayah::count()` → **0**
- Only `SprintOneQuranSeeder` existed, covering **surah_number 112–114** only (15 ayahs) — confirmed by reading its source; it was the only seeder registered in `DatabaseSeeder`.
- **Dependency check** — `Mission`, `Hafazan`, `Murajaah`, `BankHafazan`, and `Dashboard` modules were grepped for `Surah`/`Ayah` usage:
  - `Hafazan`: `QuranController` (`GET /surahs`, `GET /surahs/{surah}/ayahs`), `StartHafazanSession`/`CompleteHafazanSession` validate ayah ranges against `Surah`/`Ayah`.
  - `Mission`: `SelectMission` validates `surahs[].end_ayah` against `Surah.ayah_count`.
  - `Murajaah`/`BankHafazan`: read `Ayah`/`Surah` via `MemorizationBank.ayah_id` relation (`ayah.surah` eager-load), no writes.
  - **All 50 feature tests create their own `Surah`/`Ayah` fixtures inline via `RefreshDatabase` + `Surah::query()->create(...)`/`Ayah::query()->create(...)`** — none of them depend on seeded data, so reseeding is fully decoupled from the test suite.

---

## 3. Source Dataset

**Source:** [api.alquran.cloud](https://alquran.cloud) (Al Quran Cloud REST API), edition **`quran-uthmani`** (Tanzil Uthmani script, the same source text used by Tanzil.net and widely used in Hafazan apps).

- Fetched once via two HTTPS requests (`/v1/quran/quran-uthmani`), returning all 114 surahs / 6,236 ayahs in a single JSON payload.
- Per the API's edition metadata, this is the **Tanzil Uthmani text (v1.1)**, which is in the public domain for non-commercial and commercial redistribution under Tanzil's terms (unmodified Arabic text).

**Post-processing applied** (one-time, via a local script — not part of the runtime seeder):

1. Stripped the leading UTF-8 BOM (`﻿`) present on Surah 1's first ayah.
2. Stripped the embedded **Bismillah prefix** (`بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ`) from ayah 1 of every surah **except Surah 1** (where Bismillah *is* ayah 1) **and Surah 9** (which has no Bismillah). This matches the convention already used by the old `SprintOneQuranSeeder` for surahs 112–114 (verified byte-for-byte identical after stripping), so re-seeding those 3 surahs produces the same Arabic text as before.
3. Derived `name_arabic` by stripping the `سُورَةُ ` ("Surah of") prefix from the API's `name` field, leaving the bare surah name (e.g. `النَّاسِ`).
4. Took `juz_number` and `page_number` per ayah directly from the API (previously hardcoded to `juz_number = 30` for all ayahs in the old seeder).
5. Captured each ayah's **global ayah number** (1–6236) to build `audio_url` via the existing `config('hifzu.quran_audio')` helper (`cdn.islamic.network/quran/audio/{bitrate}/{edition}/{global}.mp3`) — identical scheme to the old seeder.
6. **Dropped all translation text** — the dataset contains **Arabic (`text_uthmani`) only**. No tafsir, no word-by-word, no tajwid colouring/markup.

Result: `database/seeders/data/quran.json` — a flat array of 114 surah objects, each with `surah_number`, `name_arabic`, `name_transliteration`, `name_translation`, `revelation_type`, `ayah_count`, `juz_start`, and an `ayahs` array of `{ayah_number, juz_number, page_number, text_uthmani, global_number}`. **1.85 MB** total.

---

## 4. Implementation

| File | Change |
|---|---|
| `database/seeders/data/quran.json` | **New.** Bundled dataset (114 surahs, 6,236 ayahs, Arabic-only). |
| `database/seeders/FullQuranSeeder.php` | **New.** Reads `data/quran.json`, `updateOrCreate`s each surah and ayah inside a single `DB::transaction`. Explicitly sets `text_translation => null` for determinism (overwrites any pre-existing translation text). Builds `audio_url` the same way the old seeder did. |
| `database/seeders/DatabaseSeeder.php` | Calls `FullQuranSeeder::class` instead of the removed `SprintOneQuranSeeder::class`. |
| `database/seeders/SprintOneQuranSeeder.php` | **Removed** — fully superseded (its 3 surahs are a strict subset of the new dataset, with identical Arabic text). |

No migrations, models, policies, controllers, resources, actions, or routes in **Mission, Hafazan, Murajaah, BankHafazan, Dashboard, or Student Account** were touched.

`updateOrCreate` keys (`surah_number` for surahs; `(surah_id, ayah_number)` for ayahs) make the seeder **idempotent** — running it repeatedly does not create duplicates or change UUIDs of existing rows.

---

## 5. Performance Considerations

- **Seed time:** `php artisan migrate:fresh --seed` (SQLite) → full migration + seed of 114 surahs / 6,236 ayahs completes in **~1.7s** for the seeder step (total command ~2.0s).
- The whole import runs inside one `DB::transaction`, avoiding 6,350 autocommits on SQLite.
- `updateOrCreate` performs a `SELECT` + `INSERT`/`UPDATE` per row (~12,700 queries total). This is acceptable for a one-time/occasional seed operation and is portable to PostgreSQL without changes (no SQLite-specific SQL used).
- Dataset is a single static JSON file (1.85 MB) checked into the repo — no network access required at seed time, no external API dependency at runtime.
- Existing indexes (`surah_number` unique, `(surah_id, ayah_number)` unique, `juz_number`, `page_number`) already cover the query patterns used by `QuranController`, `SelectMission`, and the Hafazan/Murajaah/BankHafazan modules — no new indexes were needed.

---

## 6. Verification Results

Ran `php artisan migrate:fresh --seed` then inspected via `tinker`:

| Check | Result |
|---|---|
| Total surahs | **114** (1–114, no gaps) |
| Total ayahs | **6,236** |
| `SUM(surahs.ayah_count)` | **6,236** (matches ayah row count exactly) |
| Ayahs with non-null `text_translation` | **0** (Arabic-only, as required) |
| `juz_number` range | **1–30** |
| `page_number` range | **1–604** (standard Madani Mushaf pagination) |
| Surah 1 (Al-Fatihah) ayah 1 | `بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ` (Bismillah, correctly kept as ayah 1) |
| Surah 112 (Al-Ikhlas) ayah 1 | `قُلْ هُوَ ٱللَّهُ أَحَدٌ` (Bismillah correctly stripped, matches old seeder's text byte-for-byte) |
| Surah 2 (Al-Baqarah) ayah count | 286 (matches `ayah_count` and actual row count) |
| `(surah_id, ayah_number)` distinct pairs | 6,236 (no duplicates, unique constraint satisfiable) |
| Re-running `db:seed --class=FullQuranSeeder` | Counts remain 114 / 6,236 (idempotent) |

---

## 7. Test Results

```
php artisan test
Tests:    50 passed (241 assertions)
Duration: 1.39s
```

All 50 existing feature tests pass unchanged (`AuthApiTest`, `BankHafazanApiTest`, `ChildApiTest`, `ConvertChildToStudentApiTest`, `DashboardApiTest`, `HafazanApiTest`, `MissionApiTest`, `MurajaahApiTest`, `PasswordResetApiTest`, `StudentAuthApiTest`). These tests use `RefreshDatabase` and create their own `Surah`/`Ayah` fixtures, so they are independent of the seed data — no test changes were required, and none were added, since the dataset change is purely additive seed data with no new behavior to cover (the `GET /surahs` and `GET /surahs/{surah}/ayahs` endpoints and their request/response shapes are unchanged).

---

## 8. Summary

The Quran dataset foundation for HIFZU Beta is now complete:

- **114/114 surahs**, **6,236/6,236 ayahs**, Arabic Uthmani script only.
- No translation, tafsir, word-by-word, or tajwid data — matches the "lightweight, Arabic-only" requirement.
- Single static JSON file, transaction-wrapped idempotent seeder, ~1.7s to seed, no SQLite-specific behavior (portable to PostgreSQL).
- Mission, Hafazan, Murajaah, BankHafazan, Dashboard, and Student Account modules are untouched and fully passing (50/50 tests).
