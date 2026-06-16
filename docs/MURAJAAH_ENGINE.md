# Murajaah Engine

The Murajaah Engine is the spaced-repetition revision system that schedules,
tracks, and scores recall sessions for previously memorized ayahs. It is the
source of truth for the dashboard's "due today", "current streak", and
"total XP" figures.

It is composed of three modules:

- **BankHafazan** — owns `memorization_bank`, the per-`(child, ayah)`
  scheduling/state table, and the `SpacedRepetitionEngine` that recalculates
  it after every review.
- **Murajaah** — owns `murajaah_sessions`, the revision-session lifecycle
  (schedule → start → complete/abandon), and the due-queue endpoint.
- **Child** — owns the child's aggregate progress (`total_xp`,
  `current_streak`, `longest_streak`, `last_activity_date`), updated via
  `RecordChildProgress`.

The **Hafazan** module (first-time memorization) also feeds into the engine:
completing a Hafazan session creates the initial `memorization_bank` row for
each attempted ayah, seeding the schedule that Murajaah later revises.

---

## 1. Architecture

```
┌──────────────────┐        ┌──────────────────────────┐
│  Hafazan module   │        │      Murajaah module      │
│ CompleteHafazan-  │        │  CreateMurajaahSession     │
│ Session           │        │  ListDueMurajaah           │
│                   │        │  ListMurajaahSessions       │
│                   │        │  UpdateMurajaahSession      │
│                   │        │  DeleteMurajaahSession      │
│                   │        │  CompleteMurajaahSession    │
└─────────┬─────────┘        └───────────┬────────────────┘
          │  per attempted ayah          │  per attempted ayah
          ▼                              ▼
   ┌───────────────────────────────────────────────┐
   │   BankHafazan: ReviewMemorizationBankEntry      │
   │   → SpacedRepetitionEngine::review()            │
   │   → MemorizationBankRepository::save()          │
   └───────────────────┬─────────────────────────────┘
                        │ writes
                        ▼
              memorization_bank (per child/ayah)

          ┌─────────────────────────────────────┐
          │  Child: RecordChildProgress           │
          │  → total_xp, current_streak,          │
          │    longest_streak, last_activity_date │
          └─────────────────────────────────────┘
```

### Key classes

| Layer | Class | Responsibility |
|---|---|---|
| Domain Service | `App\Modules\BankHafazan\Domain\Services\SpacedRepetitionEngine` | Pure function: given a `memorization_bank` row + review outcome, returns the new ease factor, interval, status, retention score, and `next_revision_at`. |
| Action | `App\Modules\BankHafazan\Application\Actions\ReviewMemorizationBankEntry` | Finds or creates the bank row for `(child, ayah)`, runs it through the engine, persists it. Called once per attempted ayah. |
| Action | `App\Modules\Child\Application\Actions\RecordChildProgress` | Adds earned XP to `children.total_xp` and recomputes `current_streak` / `longest_streak` / `last_activity_date`. Called once per completed session (Hafazan or Murajaah). |
| Action | `App\Modules\Murajaah\Application\Actions\CompleteMurajaahSession` | Validates attempts, marks the session `completed`, then calls `ReviewMemorizationBankEntry` per ayah and `RecordChildProgress` once — all inside one `DB::transaction`. |
| Action | `App\Modules\Hafazan\Application\Actions\CompleteHafazanSession` | Same integration on the memorization side: after marking the Hafazan session `completed`, calls `ReviewMemorizationBankEntry` per ayah and `RecordChildProgress` once. |
| Action | `App\Modules\Murajaah\Application\Actions\ListDueMurajaah` | Returns `memorization_bank` rows where `next_revision_at <= date` for a child, ordered soonest-first. |

### Design decisions

- **No `murajaah_schedules` table.** `memorization_bank` *is* the schedule —
  one row per `(child_id, ayah_id)` holding the current spaced-repetition
  state (`ease_factor`, `interval_days`, `next_revision_at`, etc.).
- `murajaah_sessions` is an **event/audit log** of revision sessions
  (scheduled, in-progress, completed, abandoned), not a schedule. It never
  drives `next_revision_at` directly — only `SpacedRepetitionEngine` does.
- XP and streaks are updated **synchronously**, in the same transaction as
  session completion — no background jobs, no `xp_logs`/`badges` writes (out
  of scope; those need their own catalogs/models).

---

## 2. Database

### `memorization_bank`

Per-`(child_id, ayah_id)` current-state row. Unique on `(child_id, ayah_id)`.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `child_id` | uuid, FK → `children` | restrict on delete |
| `ayah_id` | uuid, FK → `ayahs` | restrict on delete |
| `latest_hafazan_session_id` | uuid, FK → `hafazan_sessions`, nullable | set when a Hafazan completion touches this ayah |
| `memorization_status` | string(30), default `learning` | `learning` \| `memorized` \| `mastered` \| `weak` |
| `retention_score` | decimal(5,2), nullable | `successful_recalls / (successful_recalls + failed_recalls) * 100` |
| `successful_recalls` | unsigned int, default 0 | |
| `failed_recalls` | unsigned int, default 0 | |
| `repetition_count` | unsigned int, default 0 | consecutive successful reviews; resets to 0 on failure |
| `ease_factor` | decimal(5,2), default 2.50 | SM-2 ease factor, floor 1.30 |
| `interval_days` | unsigned smallint, default 1 | **added by `2026_06_15_000001_add_interval_days_to_memorization_bank_table`** |
| `memorized_at` | timestamptz, nullable | set the first time status becomes `memorized`/`mastered` |
| `last_reviewed_at` | timestamptz, nullable | updated on every review |
| `next_revision_at` | timestamptz, nullable | drives the due queue |
| audit/soft-delete | `created_by`/`updated_by`/`deleted_by`, timestamps | |

Indexes: `(child_id, next_revision_at)`, `(child_id, memorization_status, deleted_at)`, `(ayah_id, memorization_status)`.

### `murajaah_sessions`

Revision session event log.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `child_id` | uuid, FK → `children` | |
| `surah_id` | uuid, FK → `surahs` | |
| `start_ayah`, `end_ayah` | unsigned smallint | revision range |
| `status` | string(30), default `scheduled` | `scheduled` \| `in_progress` \| `completed` \| `abandoned` |
| `murajaah_type` | string(30), default `scheduled` | `scheduled` \| `manual` \| `weak_ayah` \| `mission` |
| `duration_seconds` | unsigned int, default 0 | |
| `accuracy_score` | decimal(5,2), nullable | `recalled / total_attempts * 100`, set on completion |
| `mistakes_count` | unsigned int, default 0 | sum of attempt `mistakes_count` |
| `xp_earned` | unsigned int, default 0 | set on completion |
| `scheduled_at`, `started_at`, `completed_at` | timestamptz, nullable | |
| audit/soft-delete | `created_by`/`updated_by`/`deleted_by`, timestamps | |

Indexes: `(child_id, status, scheduled_at)`, `(child_id, completed_at)`, `(surah_id, status)`, `(murajaah_type, status)`.

### `children` (fields touched by the engine)

| Column | Updated by | Rule |
|---|---|---|
| `total_xp` | `RecordChildProgress` | `total_xp += xp_earned` |
| `current_streak` | `RecordChildProgress` | see [Streak rules](#6-streak-rules) |
| `longest_streak` | `RecordChildProgress` | `max(longest_streak, current_streak)` |
| `last_activity_date` | `RecordChildProgress` | set to today's date |

---

## 3. Endpoints

All routes are under `auth:sanctum`, prefix `api/v1`, route names `api.v1.murajaah.*`.

| Method | Path | Action | Notes |
|---|---|---|---|
| `GET` | `/children/{child}/murajaah/due` | `ListDueMurajaah` | Query: `date` (default today), `limit` (1–100, default 20). Returns `memorization_bank` rows (as `BankHafazanItem`) where `next_revision_at <= date`, soonest first. |
| `GET` | `/children/{child}/murajaah/sessions` | `ListMurajaahSessions` | Query: `status`, `type`, `page`, `per_page` (default 15). Paginated `MurajaahSession` collection. |
| `POST` | `/children/{child}/murajaah/sessions` | `CreateMurajaahSession` | Body: `surah_id`, `start_ayah`, `end_ayah`, `murajaah_type`, optional `status` (`scheduled`\|`in_progress`), `scheduled_at`, `started_at`. Validates `end_ayah <= surah.ayah_count`. Returns `201`. |
| `GET` | `/murajaah/sessions/{session}` | — | Fetch a single session (ownership-checked). |
| `PATCH` | `/murajaah/sessions/{session}` | `UpdateMurajaahSession` | Body: `status` (`scheduled`\|`in_progress`\|`abandoned`), `scheduled_at`, `started_at`, `duration_seconds`. **409** if the session is not `scheduled`/`in_progress`. |
| `DELETE` | `/murajaah/sessions/{session}` | `DeleteMurajaahSession` | Soft-deletes the session. **409** if not `scheduled`/`in_progress`. Returns `204`. |
| `POST` | `/murajaah/sessions/{session}/complete` | `CompleteMurajaahSession` | Body: `duration_seconds`, `attempts[]` (`ayah_id`, `recalled`, `repetitions`, `mistakes_count?`). One attempt per ayah in the session's range, or `422`. **409** if not `scheduled`/`in_progress`. |

Authorization: `MurajaahSessionPolicy::create` checks the child belongs to the
authenticated parent; `::view` checks the session's child belongs to the
authenticated parent (used for show/update/destroy/complete — failing this
returns `403`). The `409` "not modifiable" check is a separate state check
(`MurajaahSession::isModifiable()`), independent of ownership.

---

## 4. Scheduling Algorithm

`SpacedRepetitionEngine::review(MemorizationBank $bank, bool $recalled, int $mistakesCount)`
implements an SM-2-derived algorithm. It is called once per ayah, from both
`CompleteHafazanSession` (first memorization) and `CompleteMurajaahSession`
(revision).

### 1. Map the outcome to a quality score (0–5)

| Condition | Quality |
|---|---|
| `recalled === false` | 2 |
| `recalled === true` and `mistakes_count > 0` | 4 |
| `recalled === true` and `mistakes_count === 0` | 5 |

### 2. Quality < 3 (failed recall)

- `failed_recalls += 1`
- `repetition_count = 0`
- `interval_days = 1`
- `memorization_status`: stays `learning` if it was `learning`, otherwise becomes `weak`
- `ease_factor` is **unchanged**

### 3. Quality ≥ 3 (successful recall)

- `successful_recalls += 1`
- `ease_factor = max(1.3, ease_factor + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02)))`
  - quality 5 → `+0.10`
  - quality 4 → `+0.00`
- `repetition_count += 1`
- `interval_days`:
  - `repetition_count === 1` → `1`
  - `repetition_count === 2` → `6`
  - otherwise → `round(previous_interval_days * ease_factor)`
- `memorization_status`:
  - `repetition_count >= 5 && ease_factor >= 2.5` → `mastered`
  - `repetition_count >= 2` → `memorized`
  - otherwise → `learning` (if it was `weak`, it is promoted back to `learning`)

### 4. Always recomputed

- `retention_score = round(successful_recalls / (successful_recalls + failed_recalls) * 100, 2)` (or `null` if no reviews yet)
- `last_reviewed_at = now()`
- `next_revision_at = now() + interval_days days`
- `memorized_at`: set to `now()` the first time `memorization_status` becomes `memorized`/`mastered`; otherwise unchanged

### New bank entries

`ReviewMemorizationBankEntry` calls
`MemorizationBankRepository::firstOrNewForChildAndAyah()`, which initializes
new rows with `ease_factor = 2.5`, `repetition_count = 0`, `interval_days = 1`,
`successful_recalls = 0`, `failed_recalls = 0`, `memorization_status = learning`
before running them through the same algorithm above.

---

## 5. XP Rules

XP is awarded once per completed session (Hafazan or Murajaah), based on the
number of ayahs **recalled correctly** in that session:

| Session type | XP per recalled ayah | Rationale |
|---|---|---|
| Hafazan (first memorization) | **10** | `CompleteHafazanSession`: `xp_earned = recalled_count * 10` |
| Murajaah (revision) | **5** | `CompleteMurajaahSession::XP_PER_RECALLED_AYAH`: revision sessions award half the XP of first-time memorization |

The session's `xp_earned` column stores this total, and the same value is
passed to `RecordChildProgress::execute($child, $xpEarned, $userId)`, which
adds it to `children.total_xp`.

Ayahs marked `recalled = false` earn no XP, but are still scored by the
spaced-repetition engine (they increase `failed_recalls` and reset the
interval).

---

## 6. Streak Rules

`RecordChildProgress` recomputes the streak every time a session (Hafazan or
Murajaah) is completed, based on `children.last_activity_date`:

| `last_activity_date` | New `current_streak` |
|---|---|
| Today | unchanged (`current_streak`) — multiple sessions in one day don't inflate the streak |
| Yesterday | `current_streak + 1` |
| Anything else (including `null`, i.e. first-ever activity) | reset to `1` |

After computing the new streak:

- `longest_streak = max(longest_streak, current_streak)`
- `last_activity_date = today`

There is no separate "streak freeze" or recovery mechanism — a missed day
resets `current_streak` to `1` on the next completed session.
