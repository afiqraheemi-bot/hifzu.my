# Murajaah Engine Lock

Date locked: 2026-06-15
Status: **LOCKED — describes the spaced-repetition scheduling engine as currently implemented.** This document is descriptive, not a design proposal. The algorithm, formulas, and intervals below are frozen; any change requires a written rationale, an updated version of this document, and explicit approval per §12.

---

## 1. Source of Truth

- **Algorithm:** `app/Modules/BankHafazan/Domain/Services/SpacedRepetitionEngine.php` — single public method `review(MemorizationBank $bank, bool $recalled, int $mistakesCount): array`. This is the **only** place the SM-2-style scheduling math is implemented.
- **Orchestration:** `app/Modules/BankHafazan/Application/Actions/ReviewMemorizationBankEntry.php` — finds-or-creates the `memorization_bank` row, calls the engine, persists the result.
- **Storage model:** `database/migrations/2026_06_14_000009_create_memorization_bank_table.php` + `database/migrations/2026_06_15_000001_add_interval_days_to_memorization_bank_table.php`, model `app/Modules/BankHafazan/Infrastructure/Models/MemorizationBank.php`.
- **Callers:** `app/Modules/Hafazan/Application/Actions/CompleteHafazanSession.php` and `app/Modules/Murajaah/Application/Actions/CompleteMurajaahSession.php` — both loop over per-ayah attempts and call `ReviewMemorizationBankEntry::execute()` once per ayah.
- **Repository:** `app/Modules/BankHafazan/Infrastructure/Repositories/EloquentMemorizationBankRepository.php` — `firstOrNewForChildAndAyah` (new-row defaults), `save`, `allForChild`, `dueForChild`.

---

## 2. Scheduling Algorithm (step by step)

`SpacedRepetitionEngine::review($bank, $recalled, $mistakesCount)`:

1. **Map inputs to a quality score** (§4).
2. **Load current state** (or defaults for a brand-new entry): `ease_factor` (default `2.5`), `repetition_count` (default `0`), `interval_days` (default `1`), `successful_recalls`/`failed_recalls` (default `0`), `memorization_status` (default `'learning'`).
3. **Branch on quality < 3** (only possible when `recalled === false`, quality `2`):
   - **Failure:** `failed_recalls++`, `repetition_count = 0`, `interval_days = 1`, status demoted per §7.
   - **Success** (quality `4` or `5`): update ease factor (§3), increment `repetition_count`, recompute `interval_days` (§4), `successful_recalls++`, status promoted/held per §7.
4. **Recompute `retention_score`** from cumulative `successful_recalls`/`failed_recalls` (§5).
5. **Persist**: `ease_factor`, `repetition_count`, `interval_days`, `successful_recalls`, `failed_recalls`, `retention_score`, `memorization_status`, `last_reviewed_at = now()`, `next_revision_at = now() + interval_days days`, and `memorized_at` (set once, first time status becomes `memorized`/`mastered`; never overwritten thereafter).

`next_revision_at` is **always** computed from `Carbon::now()` at review time — never from the previous `next_revision_at` or `last_reviewed_at`. There is no "overdue" compounding; a late review simply schedules `interval_days` from the moment it happens.

---

## 3. Ease Factor Logic

Updated **only on success** (quality ≥ 3). On failure, ease factor is unchanged.

```php
$easeFactor = max(1.3, $easeFactor + (0.1 - (5 - $quality) * (0.08 + (5 - $quality) * 0.02)));
```

Given the only two quality values that reach this line are `4` and `5`:

| Quality | Delta | Effect |
|---|---|---|
| `5` (recalled, 0 mistakes) | `0.1 - 0*(0.08+0*0.02) = +0.10` | Ease factor **+0.10** |
| `4` (recalled, ≥1 mistake) | `0.1 - 1*(0.08+1*0.02) = 0.00` | Ease factor **unchanged** |

- **Floor:** `1.3` (clamped via `max(1.3, ...)`).
- **No ceiling.**
- **Stored** rounded to 2 decimals (`round($easeFactor, 2)`), column `decimal(5,2)`.
- **Default/initial value:** `2.50` (migration default and `EloquentMemorizationBankRepository` new-row default both agree).

---

## 4. Interval Calculation

Updated only on success, after `repetition_count` is incremented:

```php
$repetitionCount++;
$intervalDays = match (true) {
    $repetitionCount === 1 => 1,
    $repetitionCount === 2 => 6,
    default => (int) round($intervalDays * $easeFactor),
};
```

Standard SM-2 schedule:

| `repetition_count` after increment | `interval_days` |
|---|---|
| 1 | 1 |
| 2 | 6 |
| ≥3 | `round(previous_interval_days × ease_factor)`, cast to int |

**On failure:** `interval_days = 1` and `repetition_count = 0` — a hard reset, regardless of how high the interval had grown.

`next_revision_at = now() + interval_days days` (§2 step 5), always relative to the moment of review.

---

## 5. Retention Score Calculation

```php
$retentionTotal = $successfulRecalls + $failedRecalls;
$retentionScore = $retentionTotal > 0
    ? round($successfulRecalls / $retentionTotal * 100, 2)
    : null;
```

- A **lifetime cumulative** percentage (`successful_recalls / (successful_recalls + failed_recalls) * 100`), not session-scoped, not time-windowed, not weighted by recency.
- Rounded to 2 decimals, stored as `decimal(5,2)` nullable, cast `'retention_score' => 'decimal:2'` on the model.
- Can only be `null` if both counters are zero — does not occur in practice, since every call to `review()` increments exactly one of `successful_recalls`/`failed_recalls` before this calculation runs.

---

## 6. Quality Score Mapping

The **only** place `recalled`/`mistakesCount` (the inputs from `CompleteHafazanSession`/`CompleteMurajaahSession`) are translated into the engine's internal "quality":

```php
$quality = match (true) {
    ! $recalled => 2,
    $mistakesCount > 0 => 4,
    default => 5,
};
```

| `recalled` | `mistakesCount` | Quality |
|---|---|---|
| `false` | (any) | `2` |
| `true` | `> 0` | `4` |
| `true` | `0` | `5` |

- Only **three** quality values are ever produced: `2`, `4`, `5`. The classic SM-2 "barely passed" tier (`3`) never occurs.
- Quality `< 3` (i.e. `2`) is the **only** branch condition checked — it triggers the failure path (§3, §4, §7). Quality `4` vs `5` affects only the ease-factor delta (§3): `5` → `+0.10`, `4` → `+0.00`.
- The exact numeric value of `mistakesCount` (beyond zero vs. non-zero) has **no further effect** on the engine — `mistakesCount = 1` and `mistakesCount = 10` produce identical scheduling output.

---

## 7. Status Transitions

### `memorization_bank.memorization_status`

Allowed values (validated in `MemorizationBankController`, `Rule::in('learning,weak,memorized,mastered')`): **`learning`** (default for new entries), **`weak`**, **`memorized`**, **`mastered`**.

**On failure** (quality `2`):
```php
$status = $status === 'learning' ? 'learning' : 'weak';
```
- `learning` → stays `learning`.
- `weak` / `memorized` / `mastered` → becomes `weak`.

**On success** (quality `4`/`5`), after `repetition_count` and `ease_factor` are updated:
```php
$status = match (true) {
    $repetitionCount >= 5 && $easeFactor >= 2.5 => 'mastered',
    $repetitionCount >= 2 => 'memorized',
    default => $status === 'weak' ? 'learning' : $status,
};
```
- `repetition_count ≥ 5` **and** `ease_factor ≥ 2.5` → `mastered`.
- else `repetition_count ≥ 2` → `memorized`.
- else (`repetition_count === 1`, i.e. the first success after a reset): if status was `weak`, it becomes `learning`; otherwise unchanged.

`memorized_at` is set the **first** time status becomes `memorized` or `mastered`, via `$bank->memorized_at ?? $now` — never recomputed or cleared once set, even if the entry later regresses to `weak`.

### `murajaah_sessions.status`

Default: `'scheduled'` (migration). Observed values across the module: `scheduled`, `in_progress`, `completed`, `abandoned`.

- `scheduled` → set on creation (`CreateMurajaahSession`); also the `murajaah_type` default.
- `in_progress` → settable on create/update.
- `completed` → set **only** by `CompleteMurajaahSession` (`'status' => 'completed'`).
- `abandoned` → settable via `UpdateMurajaahSessionRequest`.
- `MurajaahSession::isModifiable()` → `in_array($status, ['scheduled', 'in_progress'], true)`. Once `completed` (and presumably `abandoned`), a session is locked — a test confirms `PATCH` to `abandoned` on a `completed` session returns `409`.

`murajaah_type` (separate field, default `'scheduled'`): `scheduled`, `manual`, `weak_ayah`, `mission`.

---

## 8. Memorization Bank Interaction

- **Sole write path:** `ReviewMemorizationBankEntry::execute($childId, $ayahId, $recalled, $mistakesCount, $userId, ?$hafazanSessionId)`:
  1. `firstOrNewForChildAndAyah($childId, $ayahId)` — existing row, or a new in-memory model seeded with `memorization_status='learning'`, `ease_factor=2.5`, `repetition_count=0`, `interval_days=1`, `successful_recalls=0`, `failed_recalls=0`.
  2. `SpacedRepetitionEngine::review(...)`.
  3. If `$hafazanSessionId` provided, merge `latest_hafazan_session_id = $hafazanSessionId` into the attributes.
  4. `save()` — fills attributes, sets `created_by`/`updated_by`, persists.

- **Two callers, one per ayah-attempt:**
  - `CompleteHafazanSession::execute` — passes `$completed->id` as `$hafazanSessionId`, so `latest_hafazan_session_id` is updated.
  - `CompleteMurajaahSession::execute` — does **not** pass a session id; `latest_hafazan_session_id` is left untouched on Murajaah completions (it only ever points to the Hafazan session that last touched the entry, or stays `null` if the entry was created entirely via Murajaah).

- **Read paths:**
  - `allForChild` — `GET /api/v1/children/{child}/bank-hafazan`, optional `memorization_status` filter, ordered by `next_revision_at`.
  - `dueForChild` — `whereDate('next_revision_at', '<=', today)`, ordered by `next_revision_at`; used by `ListDueMurajaah` for `GET /api/v1/children/{child}/murajaah/due`.

---

## 9. Dashboard Interaction

`GetDashboard::execute` exposes:

```php
'murajaah' => [
    'due_today' => $this->dashboard->murajaahDueToday($childId),
],
```

`EloquentDashboardRepository::murajaahDueToday`:
```php
MemorizationBank::query()
    ->where('child_id', $childId)
    ->whereDate('next_revision_at', '<=', now()->toDateString())
    ->count();
```

- **A count only** — all `memorization_bank` rows for the child with `next_revision_at <= today`, regardless of `memorization_status`. Not a list, not filtered by status.
- No other dashboard field reads `memorization_bank`, `retention_score`, `ease_factor`, or `murajaah_sessions`. `memorized_verses.count` comes from `hafazan_attempts` (`result = 'recalled'`), not from this engine.

---

## 10. XP Interaction

`CompleteMurajaahSession`:

```php
private const XP_PER_RECALLED_AYAH = 5; // "Revision sessions award half the XP of a first-time Hafazan memorization."

$recalled = count(array_filter($attempts, fn ($a) => $a['recalled']));
$accuracy = round(($recalled / count($attempts)) * 100, 2);   // -> accuracy_score
$xpEarned = $recalled * self::XP_PER_RECALLED_AYAH;            // -> xp_earned (5 per recalled ayah)
```

- `mistakes_count` (session-level) = `array_sum(array_column($attempts, 'mistakes_count'))`.
- For comparison, `CompleteHafazanSession` uses `$recalled * 10` (Hafazan = 10 XP/ayah, Murajaah = 5 XP/ayah — exactly half, as the source comment states).
- After persisting the session, **inside the same transaction**:
  1. `ReviewMemorizationBankEntry::execute` runs per attempt (§8) — this is the only link between the SM-2 engine and Murajaah completion.
  2. `RecordChildProgress::execute($completed->child, $xpEarned, $parentId)` — updates `children.total_xp`, `current_streak`, `longest_streak`, `last_activity_date` (shared with Hafazan; full formula documented in [GAMIFICATION_LOCK.md](GAMIFICATION_LOCK.md)).

**The spaced-repetition engine itself has no XP awareness** — `xp_earned` is computed independently from `recalled`/`mistakes_count` in the calling action, not derived from `ease_factor`, `interval_days`, or `memorization_status`.

---

## 11. Test-Pinned Values

`tests/Feature/MurajaahApiTest.php::test_parent_can_complete_a_revision_session_and_recompute_schedule` seeds a `memorization_bank` row at `memorization_status='memorized'`, `ease_factor=2.5`, `repetition_count=1`, `interval_days=1`, `successful_recalls=1`, `failed_recalls=0`, then completes a 3-ayah session with attempts `[recalled=true,mistakes=0]`, `[recalled=true,mistakes=1]`, `[recalled=false,mistakes=2]`. Asserted results:

| | Result | Confirms |
|---|---|---|
| `xp_earned` | `10` | `recalled(2) * 5` |
| `mistakes_count` | `3` | `sum(0,1,2)` |
| `memorization_bank` row count | `3` | new rows auto-created for ayahs 2 & 3 |
| ayah 1 (`repetition_count` 1→2, quality 5) | `repetition_count=2`, `interval_days=6`, `memorization_status='memorized'` | §4 `repetition_count===2 → 6`; §7 `repetition_count≥2 → memorized` |
| ayah 3 (new entry, `recalled=false`) | `repetition_count=0`, `interval_days=1`, `failed_recalls=1` | §4/§7 failure reset |
| Child progress | `total_xp=10`, `current_streak=1` | first-ever activity → streak reset to 1 |

These values are consistent with §3–§7 and serve as the regression baseline — any future change to the formulas must update this test and this document together.

---

## 12. Acceptance Criteria & Change Policy

**Acceptance criteria** — this document remains accurate as long as:

- [ ] `SpacedRepetitionEngine::review()` remains the sole scheduling implementation, with the exact quality mapping (§6), ease-factor formula (§3), interval formula (§4), and status-transition rules (§7) above.
- [ ] `ease_factor` floor remains `1.3`, default `2.50`.
- [ ] `interval_days` sequence remains `1 → 6 → round(prev × ease_factor)`, with hard reset to `1` on failure.
- [ ] `retention_score` remains `successful_recalls / (successful_recalls + failed_recalls) * 100`, lifetime-cumulative.
- [ ] `memorization_status` values remain exactly `learning`, `weak`, `memorized`, `mastered` with the transition rules in §7.
- [ ] `murajaah_sessions.status` values remain `scheduled`, `in_progress`, `completed`, `abandoned`, with `completed` sessions immutable.
- [ ] Murajaah XP remains `recalled_count * 5` (half of Hafazan's `recalled_count * 10`).
- [ ] `tests/Feature/MurajaahApiTest.php` and `tests/Feature/BankHafazanApiTest.php` pass unchanged.

**Change policy:** any change to the formulas, thresholds, status values, or XP constant in this document requires (1) a written rationale for why the current algorithm is insufficient, (2) an updated version of this document with changed sections clearly marked, and (3) explicit approval before merge. This lock does **not** prohibit adding *new*, additive fields/behaviors (e.g. a new `memorization_status` value used only by a future feature) — but any change to the *existing* formulas/values listed above is in scope and requires approval.
