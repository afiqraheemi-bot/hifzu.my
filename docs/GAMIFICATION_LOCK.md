# Gamification Lock

Date locked: 2026-06-15
Status: **LOCKED — describes the gamification model (XP, level, streaks) as currently implemented for Beta.** This document is descriptive, not a design proposal. No balancing changes, new reward sources, or badge system are introduced by this document. Any change to the values/formulas below requires a written rationale, an updated version of this document, and explicit approval per §9.

---

## 1. XP Sources

There are exactly **two** XP sources in the codebase — no others exist (confirmed by searching every reference to `xp_earned`/`xpEarned`).

| Source | File | Formula | Constant |
|---|---|---|---|
| **Hafazan** (first-time memorization session) | `app/Modules/Hafazan/Application/Actions/CompleteHafazanSession.php:52` | `$xpEarned = $recalled * 10;` | 10 XP per recalled ayah |
| **Murajaah** (revision session) | `app/Modules/Murajaah/Application/Actions/CompleteMurajaahSession.php:18,34` | `$xpEarned = $recalled * self::XP_PER_RECALLED_AYAH;` where `XP_PER_RECALLED_AYAH = 5` | 5 XP per recalled ayah |

In both cases, `$recalled` = the count of per-ayah attempts in the completion payload where `attempt['recalled'] === true`. Ayahs marked `recalled = false` contribute **zero** XP regardless of `mistakes_count`.

The Murajaah constant's source comment states explicitly: *"Revision sessions award half the XP of a first-time Hafazan memorization."* — 5 is exactly half of 10, by design.

Both values flow into `xp_earned` on the respective session record (`hafazan_sessions.xp_earned` / `murajaah_sessions.xp_earned`) and are passed to `RecordChildProgress` (§3/§4) within the same `DB::transaction` as the session completion.

---

## 2. XP Values

| Event | XP |
|---|---|
| One ayah recalled in a Hafazan session | **+10** |
| One ayah recalled in a Murajaah session | **+5** |
| One ayah marked not-recalled (either session type) | **+0** |

No streak bonus, no first-session bonus, no perfect-session bonus, no level-up bonus — XP is purely `recalled_count × {10 or 5}`.

---

## 3. Level Calculation

**Not stored** — `children` has no `level` column, and `Child::$fillable`/`casts()` contain no level field. Level is computed **on read, in the Dashboard module only**:

`app/Modules/Dashboard/Application/Actions/GetDashboard.php`:
```php
private function xp(Child $child): array
{
    $level = intdiv($child->total_xp, 100) + 1;

    return [
        'total' => $child->total_xp,
        'level' => $level,
        'next_level_xp' => $level * 100,
    ];
}
```

| Field | Formula |
|---|---|
| `level` | `floor(total_xp / 100) + 1` |
| `next_level_xp` | `level * 100` |

Examples (test-pinned, `tests/Feature/DashboardApiTest.php`):
- `total_xp = 0` → `level = 1`, `next_level_xp = 100`.
- `total_xp = 120` → `level = 2`, `next_level_xp = 200`.

**`learning_level`** (`children.learning_level`, string, default `'beginner'`, values `beginner`/`intermediate`/`advanced`) is a **separate, manually-set field** (via `StoreChildRequest`/`UpdateChildRequest`) and is **unrelated** to XP-based `level` — it is not derived from or synced with `total_xp`.

---

## 4. Streak Calculation

`app/Modules/Child/Application/Actions/RecordChildProgress.php` — the **single** place `current_streak`/`longest_streak`/`last_activity_date` are mutated, called from both `CompleteHafazanSession` and `CompleteMurajaahSession`:

```php
$today = now()->toDateString();
$lastActivity = $child->last_activity_date?->toDateString();
$yesterday = now()->subDay()->toDateString();

$currentStreak = match ($lastActivity) {
    $today => $child->current_streak,        // same-day: no change
    $yesterday => $child->current_streak + 1, // consecutive day: +1
    default => 1,                              // gap or first-ever: reset to 1
};

return $this->children->update($child, [
    'total_xp' => $child->total_xp + $xpEarned,
    'current_streak' => $currentStreak,
    'longest_streak' => max($child->longest_streak, $currentStreak),
    'last_activity_date' => $today,
    'updated_by' => $userId,
]);
```

| `last_activity_date` | New `current_streak` |
|---|---|
| Today | unchanged (multiple sessions same day don't double-count) |
| Yesterday | `current_streak + 1` |
| Anything else (including `null` for a brand-new child, or any gap ≥ 2 days) | `1` |

`last_activity_date` is unconditionally set to today on every call. The streak is driven entirely by **calendar date of last completion**, not by time-of-day, timezone-aware "day boundary" beyond `now()->toDateString()`/`subDay()`, or session type — a Hafazan and a Murajaah completion on the same day have identical streak effects.

---

## 5. Longest Streak Logic

Same call site (`RecordChildProgress.php`):

```php
'longest_streak' => max($child->longest_streak, $currentStreak),
```

- Running maximum, recomputed on every progress-recording call.
- Can only stay the same or increase — no decay, no reset, no separate "best streak this month/year" tracking.
- Test-pinned: a fresh child completing their first-ever session gets `current_streak = 1` and `longest_streak = 1`.

---

## 6. Dashboard Usage

Endpoint: `GET /api/v1/children/{child}/dashboard` (`DashboardController::show` → `GetDashboard::execute`).

`DashboardResource` exposes, verbatim from `GetDashboard`:

```jsonc
{
  "child_id": "...",
  "xp": { "total": 0, "level": 1, "next_level_xp": 100 },
  "streak": { "current": 0, "longest": 0 },
  "memorized_verses": { "count": 0 },
  "murajaah": { "due_today": 0 },
  "mission_progress": { ... }
}
```

- `xp.total` = `children.total_xp` (raw column).
- `xp.level` / `xp.next_level_xp` = computed per §3 (not stored).
- `streak.current` = `children.current_streak`, `streak.longest` = `children.longest_streak` (raw columns).

Separately, `app/Modules/Child/Presentation/Http/Resources/ChildResource.php` (the Child CRUD resource, `GET /api/v1/children/{id}` etc.) also exposes raw `total_xp`, `current_streak`, `longest_streak`, `last_activity_date` — but **does not** include a computed `level` field. `level`/`next_level_xp` are **Dashboard-only**.

---

## 7. Schema (gamification columns)

`database/migrations/2026_06_14_000002_create_children_table.php`:

```php
$table->unsignedInteger('total_xp')->default(0);
$table->unsignedInteger('current_streak')->default(0);
$table->unsignedInteger('longest_streak')->default(0);
$table->date('last_activity_date')->nullable();
```

`Child` model casts: `last_activity_date => 'date'` (and `date_of_birth => 'date'`). `total_xp`/`current_streak`/`longest_streak` have no explicit cast — they come through as PHP integers via the underlying `unsignedInteger` columns.

No `level` column exists anywhere on `children` or any other table.

---

## 8. Future Badge Integration

A **schema-only** scaffold exists and nothing more:

- `database/migrations/2026_06_14_000014_create_badges_table.php` creates a `badges` table: `id` (uuid PK), `child_id` (FK → `children`, restrict on delete), `badge_code` (string 100), `name` (string 150), `description` (text, nullable), `icon_url` (text, nullable), `category` (string 50, nullable), `required_value` (unsignedInteger, nullable), `earned_at` (timestampTz, default current), audit columns + soft deletes. Unique on `(child_id, badge_code)`; indexes on `(child_id, earned_at)` and `(category, earned_at)`.
- **Nothing else exists**: no model, repository, policy, controller, resource, route, action, or seeder. A full search of `app/` for "badge" (case-insensitive) returns zero results. The table is not referenced by `RecordChildProgress`, `CompleteHafazanSession`, `CompleteMurajaahSession`, or the Dashboard.
- This document does not propose how badges will be awarded or surfaced — it only records that the table exists, unused, as a placeholder for future work. Designing the badge system is explicitly **out of scope** here (per task constraints: "No new badge system").

---

## 9. Acceptance Criteria & Change Policy

**Acceptance criteria** — this document remains accurate as long as:

- [ ] Hafazan XP remains `recalled_count × 10`; Murajaah XP remains `recalled_count × 5`.
- [ ] No other XP source exists outside `CompleteHafazanSession`/`CompleteMurajaahSession`.
- [ ] Level remains computed (not stored) as `floor(total_xp / 100) + 1`, with `next_level_xp = level * 100`, exposed only via the Dashboard.
- [ ] `learning_level` (`beginner`/`intermediate`/`advanced`) remains a manually-set field unrelated to XP/level.
- [ ] Streak logic remains: same-day → unchanged, previous-day → `+1`, any other gap → reset to `1`; `longest_streak = max(longest_streak, current_streak)`.
- [ ] `badges` table remains unused (no model/controller/route referencing it) unless and until a separate, approved badge-system design is implemented.
- [ ] `tests/Feature/DashboardApiTest.php`, `tests/Feature/HafazanApiTest.php`, and `tests/Feature/MurajaahApiTest.php` continue to pass with the XP/streak/level assertions cited in §1–§4.

**Change policy:** any change to XP values, the level formula, streak rules, or activation of the `badges` table requires (1) a written rationale, (2) an updated version of this document with changed sections clearly marked, and (3) explicit approval before merge. This lock does not prohibit purely additive work elsewhere in the app that does not alter these formulas/values.
