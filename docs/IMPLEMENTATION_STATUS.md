# Implementation Status

_Snapshot taken after the Murajaah Engine implementation._

## Test Suite Snapshot

| Metric | Value |
|---|---|
| Total tests | 25 |
| Passed | 25 |
| Failed | 0 |
| Skipped | 0 |
| Assertions | 144 |
| Coverage | Not measurable — no Xdebug/PCOV driver installed |

Suites: `AuthApiTest` (3), `ChildApiTest` (2), `DashboardApiTest` (3),
`HafazanApiTest` (4), `MissionApiTest` (5), `MurajaahApiTest` (7),
`ExampleTest` (1).

---

## Completed Modules

These modules' currently-specified scope (per `openapi.yaml` /
`database/SCHEMA.md`) is implemented, wired into `ModulesServiceProvider`,
and covered by passing feature tests.

### Child Management
- Full CRUD (`index`/`store`/`show`/`update`/`destroy`), parent-scoped via
  `ChildPolicy`, cross-parent access returns `404`.
- Matches all 5 child endpoints in `openapi.yaml`.
- Tests: `ChildApiTest` (2 passing).

### Murajaah Engine
- `memorization_bank` scheduling, `SpacedRepetitionEngine` (SM-2-derived),
  `murajaah_sessions` lifecycle (schedule → start → complete/abandon),
  due-queue endpoint.
- All 7 Murajaah endpoints in `openapi.yaml` implemented, including `409`
  conflict handling for non-modifiable sessions.
- Integrated with `RecordChildProgress` (XP + streaks) and
  `ReviewMemorizationBankEntry` (retention recalculation).
- Tests: `MurajaahApiTest` (7 passing). See `docs/MURAJAAH_ENGINE.md`.

---

## Partially Completed Modules

These modules have a working, tested core, but do not yet cover their full
`openapi.yaml` surface or `SCHEMA.md` scope.

### Authentication
- **Done**: register, login, logout, `me` (read profile) — all via Sanctum
  tokens, tested (`AuthApiTest`, 3 passing).
- **Missing**: `logout-all` (revoke all tokens), `forgot-password` /
  `reset-password`, `email/verification-notification`, profile update via
  `/auth/me` (PATCH). 4 of ~8 spec'd endpoints implemented.

### Mission System
- **Done**: list missions, select/create (with ayah-range validation against
  active mission), get active mission, start a pending mission. Selecting a
  new mission cancels the previous active one. Tested (`MissionApiTest`, 5
  passing).
- **Missing**: `GET/PATCH/DELETE /missions/{missionId}` (direct
  fetch/update/remove), `POST /missions/{missionId}/complete`,
  `POST /missions/{missionId}/cancel`. ~4 of 8 spec'd endpoints implemented.

### Hafazan
- **Done**: list surahs, list ayahs (range filter), start session (validated
  against active mission range), complete session (per-ayah attempt
  validation, accuracy calc, XP calc, `memorization_bank` + child progress
  side effects — all in one `DB::transaction`). Tested (`HafazanApiTest`, 4
  passing).
- **Missing**: `GET/PATCH/DELETE /hafazan/sessions/{sessionId}` beyond the
  current `show`/`complete` — no way to update or abandon an in-progress
  Hafazan session (Murajaah sessions support this; Hafazan sessions do not).

### Bank Hafazan
- **Done**: the domain layer is fully built and exercised — `MemorizationBank`
  model (now with `interval_days`), `MemorizationBankRepository`,
  `SpacedRepetitionEngine`, `ReviewMemorizationBankEntry`,
  `MemorizationBankResource`. Used internally by Hafazan/Murajaah completion
  and by the Murajaah due-queue.
- **Missing**: the module's own public REST surface — `routes/api.php` is
  still an empty stub. `GET /children/{childId}/bank-hafazan` (list/filter),
  `GET/PATCH /bank-hafazan/{bankItemId}`, and
  `GET /children/{childId}/bank-hafazan/summary` are all unimplemented, so
  parents/mobile cannot browse the memorization bank directly — only
  aggregate counts surface via the Dashboard.

### Dashboard (Parent)
- **Done**: `GET /children/{childId}/dashboard` — memorized verse count,
  current/longest streak, murajaah due-today count, active mission progress,
  level/XP. Tested (`DashboardApiTest`, 3 passing).
- **Missing**: `GET /children/{childId}/dashboard/progress` and
  `GET /children/{childId}/dashboard/activity` (both present in
  `openapi.yaml`'s Dashboard tag, neither implemented).

### Gamification (cross-cutting)
- **Done**: `children.total_xp`, `current_streak`, `longest_streak`,
  `last_activity_date` are updated synchronously on every Hafazan/Murajaah
  completion via `RecordChildProgress`. Surfaced through the Dashboard's
  `xp`/`streak` blocks.
- **Missing**: `xp_logs` (per-event XP audit trail), `badges` (catalog +
  award logic), `mastery_scores` (the weighted Hafazan/retention/consistency
  score described in `database/SCHEMA.md`). All three tables exist via
  migration but have **no models, repositories, or actions** — they are
  inert.

---

## Not Started Modules

### Teacher Dashboard
- No module directory, no `openapi.yaml` tag, no mention in
  `database/SCHEMA.md` beyond `users.role` including `teacher`. Not currently
  specified anywhere in the repo — needs a product/contract definition before
  implementation can start.

### AI Assessment
- `app/Modules/AI` contains only an empty `AIServiceProvider` (not
  registered in `ModulesServiceProvider`) and an empty route group guarded by
  a `throttle:ai` middleware alias that is **not defined anywhere**.
- No corresponding tag/endpoints in `openapi.yaml`, no AI provider
  dependency in `composer.json`, no config/env scaffolding.

### Subscription / Premium
- `app/Modules/Subscription` contains only an empty
  `SubscriptionServiceProvider` (not registered) and an empty route group.
- `openapi.yaml` specifies 7 endpoints (`plans`, `subscription`, `checkout`,
  `cancel`, `resume`, `portal`, `webhooks/{provider}`) across three payment
  providers (`stripe`, `billplz`, `toyibpay`) — none implemented, no SDKs in
  `composer.json`, no provider credentials in `.env.example`.
- `subscriptions` table exists via migration but has no model.

---

## Technical Debt

- **`AIServiceProvider` / `SubscriptionServiceProvider` are unregistered
  stubs.** They're harmless as-is (no-op `register()`, empty route groups),
  but the `throttle:ai` rate limiter referenced in `AI/routes/api.php` is not
  defined anywhere — registering that provider without first defining the
  limiter (e.g. in `AppServiceProvider::boot()` via `RateLimiter::for()`)
  will throw at runtime.
- **`xp_logs`, `badges`, `mastery_scores` tables are dead weight.** Migrations
  exist (`2026_06_14_000010/000013/000014`) but no Eloquent models reference
  them. `RecordChildProgress` mutates `children` columns directly without
  writing an audit row — if/when Gamification is built, either retrofit
  `RecordChildProgress`/`ReviewMemorizationBankEntry` to also write
  `xp_logs`, or accept that pre-Gamification XP has no event history.
- **`database/SCHEMA.md` is now slightly stale.** `memorization_bank` gained
  `interval_days` via a follow-up migration
  (`2026_06_15_000001_add_interval_days_to_memorization_bank_table`) rather
  than the original table definition; the schema doc's column list for that
  table should be updated to match.
- **Near-duplicate completion logic.** `CompleteHafazanSession` and
  `CompleteMurajaahSession` both implement "exactly one attempt per ayah in
  range" validation plus accuracy/mistake aggregation, with only the XP
  multiplier (10 vs 5) differing. Not yet worth extracting (two call sites),
  but a third spaced-repetition entry point (e.g. "weak ayah drill") should
  prompt consolidating this into a shared service.
- **No coverage tooling.** Neither Xdebug nor PCOV is installed, so
  `php artisan test --coverage` cannot run — test coverage is currently
  unmeasured and unenforceable.
- **No CI configuration.** No `.github/workflows` (or equivalent) found —
  the 25-test suite currently only runs on demand, locally.

---

## Production Blockers

These are gaps that would block a real parent-facing launch, in rough
priority order:

1. **No password recovery.** `/auth/forgot-password` and
   `/auth/reset-password` are unimplemented — a parent who forgets their
   password is permanently locked out.
2. **No email verification flow.** `/auth/email/verification-notification`
   is unimplemented, despite `users` having verification state in
   `SCHEMA.md`.
3. **Subscription module is 0% implemented.** No plans, checkout, or webhook
   handling — monetization/premium gating cannot function at all.
4. **No session revocation (`logout-all`).** A lost/stolen device cannot
   have its tokens revoked remotely.
5. **Mission lifecycle is incomplete.** Missions can be selected and started
   but never explicitly completed or cancelled via the API — only
   superseded by selecting a new mission. Mission-driven dashboard/mastery
   metrics will be inaccurate without this.
6. **Bank Hafazan has no read API.** Parents/mobile cannot inspect
   individual ayah retention state, only aggregate dashboard counts — likely
   blocks the "Bank Hafazan" mobile screens described in
   `hifzu-mobile-ux.md`.
7. **Dashboard `/progress` and `/activity` are missing.** If the mobile
   parent-dashboard UX depends on these (per `mobile-ux.md`), those screens
   have no backend yet.
8. **AI Assessment is unspecified and unimplemented.** If recitation
   assessment is part of the MVP promise, this needs a contract before any
   implementation can start.
9. **No CI gate.** Nothing currently prevents a regression from being merged
   without the test suite being run.
