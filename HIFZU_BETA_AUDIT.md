# HIFZU Beta Audit

Generated: 2026-06-14
Test suite: `php artisan test` → **50 passed (241 assertions)**, 0 failures.
Source: `php artisan route:list`, migrations, and module source code as of this commit.

---

## 1. Total API Endpoints

**36 application endpoints** under `api/v1/*` (plus framework routes: `/`, `sanctum/csrf-cookie`, `storage/{path}`, `/up`).

| Module | Method | URI |
|---|---|---|
| Auth | POST | `auth/register` |
| Auth | POST | `auth/register-student` |
| Auth | POST | `auth/login` |
| Auth | POST | `auth/forgot-password` |
| Auth | POST | `auth/reset-password` |
| Auth | GET | `auth/me` |
| Auth | PATCH | `auth/me` |
| Auth | DELETE | `auth/me` |
| Auth | POST | `auth/logout` |
| Child | GET | `children` |
| Child | POST | `children` |
| Child | GET | `children/{child}` |
| Child | PATCH | `children/{child}` |
| Child | DELETE | `children/{child}` |
| Child | POST | `children/{child}/avatar` |
| Child | POST | `children/{child}/convert-to-student` |
| Mission | GET | `children/{child}/missions` |
| Mission | POST | `children/{child}/missions` |
| Mission | GET | `children/{child}/missions/active` |
| Mission | PATCH | `children/{child}/missions/{mission}` |
| Mission | POST | `children/{child}/missions/{mission}/start` |
| Mission | POST | `children/{child}/missions/{mission}/cancel` |
| Hafazan | POST | `children/{child}/hafazan/sessions` |
| Hafazan | GET | `hafazan/sessions/{session}` |
| Hafazan | POST | `hafazan/sessions/{session}/complete` |
| Hafazan | GET | `surahs` |
| Hafazan | GET | `surahs/{surah}/ayahs` |
| Murajaah | GET | `children/{child}/murajaah/due` |
| Murajaah | GET | `children/{child}/murajaah/sessions` |
| Murajaah | POST | `children/{child}/murajaah/sessions` |
| Murajaah | GET | `murajaah/sessions/{session}` |
| Murajaah | PATCH | `murajaah/sessions/{session}` |
| Murajaah | DELETE | `murajaah/sessions/{session}` |
| Murajaah | POST | `murajaah/sessions/{session}/complete` |
| BankHafazan | GET | `children/{child}/bank-hafazan` |
| Dashboard | GET | `children/{child}/dashboard` |

**0 endpoints** registered for AI and Subscription modules (both ship only an empty route-group placeholder, and neither module's service provider is even registered — see §3).

---

## 2. Total Database Tables

**22 tables** created by migrations:

| # | Table | Used by code? |
|---|---|---|
| 1 | `users` | Yes |
| 2 | `children` | Yes |
| 3 | `surahs` | Yes |
| 4 | `ayahs` | Yes |
| 5 | `missions` | Yes |
| 6 | `mission_surahs` | Yes |
| 7 | `hafazan_sessions` | Yes |
| 8 | `hafazan_attempts` | Yes |
| 9 | `memorization_bank` | Yes |
| 10 | `mastery_scores` | **No model/usage anywhere** |
| 11 | `murajaah_sessions` | Yes |
| 12 | `subscriptions` | **No model/usage anywhere** |
| 13 | `xp_logs` | **No model/usage anywhere** |
| 14 | `badges` | **No model/usage anywhere** |
| 15 | `password_reset_tokens` | Yes |
| 16 | `personal_access_tokens` | Yes (Sanctum) |
| 17 | `sessions` | Yes (session driver = database) |
| 18 | `cache` | Yes (cache table driver) |
| 19 | `cache_locks` | Yes |
| 20 | `jobs` | Yes (queue driver = database) |
| 21 | `job_batches` | Framework default |
| 22 | `failed_jobs` | Framework default |

4 domain tables (`mastery_scores`, `subscriptions`, `xp_logs`, `badges`) exist in the schema but have **zero Eloquent models or queries** referencing them anywhere in `app/`.

---

## 3. Module-by-Module Status

| Module | Status | Notes |
|---|---|---|
| **Authentication** | ✅ Complete | Register (parent/student), login, logout, `me`, profile update, self-delete, password reset (forgot/reset), `throttle:auth` (5/min/IP) on all public auth routes. 6 tests passing. |
| **Student Account** | ✅ Complete | `register-student` (teen/adult), `convert-to-student` for existing children, broadened login (`role IN [parent, student]`), `learnerProfile` relation, ownership via `user_id` OR `account_user_id`. 9 tests passing (`StudentAuthApiTest`, `ConvertChildToStudentApiTest`). |
| **Parent Account** | ✅ Complete | Same Auth module as above; parent retains ownership after a child is converted to a student account (additive, non-destructive). |
| **Child Profile** | ✅ Complete | CRUD, avatar upload (`Storage::disk('public')`, 2MB image limit, old file cleanup), soft delete. 3 tests passing. |
| **Quran Mission** | ✅ Complete | Create/select (cancels prior active mission), list, get active, start, **update** (pending/active only), **cancel**. Ayah-range validation against surah length. 9 tests passing. |
| **Hafazan Session** | ✅ Complete | Start session, show, complete with per-ayah attempts, XP calculation (10 XP/recalled ayah), feeds memorization bank + child progress. 4 tests passing. |
| **Murajaah Engine** | ✅ Complete | Due queue (SM-2 spaced repetition via `SpacedRepetitionEngine`), manual session scheduling, list/show/update/delete/complete, 409 on completed sessions. 7 tests passing. |
| **Bank Hafazan API** | ✅ Complete (newly added) | `GET children/{child}/bank-hafazan` lists all memorization entries (with `ayah.surah`), optional `status` filter (`learning/weak/memorized/mastered`), ownership-checked via `findForParent`. 4 tests passing. Review/update logic (`ReviewMemorizationBankEntry`) already existed and is exercised by Hafazan/Murajaah completion flows. |
| **Dashboard** | ✅ Complete | Single `GET children/{child}/dashboard` aggregating memorized verse count, murajaah-due-today count, and active mission progress %. 3 tests passing. |
| **Gamification** | ⚠️ Partially complete | `total_xp`, `current_streak`, `longest_streak`, `last_activity_date` are tracked on `children` and updated by `RecordChildProgress` after every completed Hafazan session. **No badges, no XP ledger, no leaderboard** — `badges` and `xp_logs` tables exist but are never written to or read. |
| **AI Assessment** | ❌ Missing | `app/Modules/AI` is scaffold-only: an empty `routes/api.php` group (with `throttle:ai`, a rate limiter that is **never defined**) and an empty service provider with no bindings. The provider is also **not registered** in `ModulesServiceProvider`, so even the empty route group never loads. No models, actions, or domain code exist. |
| **Subscription** | ❌ Missing | Same situation as AI: `app/Modules/Subscription` has only an empty route file and an empty service provider, **not registered** in `ModulesServiceProvider`. The `subscriptions` table exists in migrations but has no model or repository. |

---

## 4. Security Review

**Authentication & sessions**
- Laravel Sanctum personal-access tokens (`HasApiTokens`), passwords hashed via bcrypt (`BCRYPT_ROUNDS=12`), `password` and `remember_token` hidden from serialization.
- Auth endpoints (`register*`, `login`, `forgot-password`, `reset-password`) are throttled to **5 requests/min per IP** via the `auth` named rate limiter.
- Password reset uses Laravel's standard `Password` broker (`password_reset_tokens`, 60-min expiry, 60s resend throttle) and a generic "if this email exists, a reset link was sent" response (no user-enumeration leak).

**Authorization**
- Consistent policy layer: `ChecksChildOwnership` trait shared by `ChildPolicy`, `MissionPolicy`, `HafazanSessionPolicy`, `MurajaahSessionPolicy`. Ownership = `child.user_id === user.id OR child.account_user_id === user.id`; account must be `role IN [parent, student]` AND `status === active`.
- Two enforcement patterns are used consistently: list/create endpoints scope via `ChildRepository::findForParent` (→ 404 if not owned), single-resource action endpoints use `Gate::authorize` (→ 403 if not owned). Both patterns are covered by tests for every module.
- Mass-assignment is scoped per-model `$fillable`; `role`/`status` are not user-settable via `PATCH auth/me` or any child/profile request.

**Rate limiting / abuse**
- Only the `auth` group is throttled. All authenticated endpoints (children, missions, hafazan, murajaah, bank-hafazan, dashboard) have **no rate limiting** — acceptable for a 10–30 user closed beta, but should be revisited before public launch.
- `app/Modules/AI/routes/api.php` references `throttle:ai`, but **no `ai` rate limiter is registered** anywhere (`AppServiceProvider` only defines `auth`). If any route is ever added to that group without first defining the limiter, it will throw at request time.

**File uploads**
- Avatar upload (`POST children/{child}/avatar`) validates `image|max:2048`, stores on the `public` disk, deletes the previous file. However **no `public/storage` symlink exists** (`php artisan storage:link` has not been run, and `storage/app/public` is empty) — uploaded avatar URLs (`APP_URL/storage/avatars/...`) will **404** until the link is created.

**Environment / config**
- Current `.env`: `APP_ENV=local`, `APP_DEBUG=true`, `DB_CONNECTION=sqlite`, `MAIL_MAILER=log`, `QUEUE_CONNECTION=database`. All fine for local/beta but **must change** for any internet-facing deployment (debug mode leaks stack traces/`.env` values on error pages).
- **No `config/cors.php`** is published — CORS behavior for the API relies entirely on Laravel's framework defaults. Must be reviewed/restricted to the actual mobile/web client origin(s) before exposing the API beyond localhost.
- `bootstrap/app.php` has empty `withMiddleware`/`withExceptions` hooks — default Laravel exception rendering (JSON for `Accept: application/json`) is relied upon; this is fine and verified by the test suite (`assertNotFound`, `assertForbidden`, `assertUnprocessable` all pass).

**Admin / account lifecycle**
- `users.status` (`active`/`suspended`) is enforced at login (`LoginParent`), but **no admin role or admin endpoint exists** to actually change a user's status — the "admin-managed" suspension policy chosen earlier can currently only be applied via direct DB access (e.g., Tinker or a manual SQL update).

---

## 5. Production Blockers

These must be addressed before any deployment beyond a local/dev machine:

1. **`APP_DEBUG=true` / `APP_ENV=local`** — must be `false`/`production` to avoid leaking stack traces and config.
2. **No real mail transport** — `MAIL_MAILER=log` means password-reset emails never reach users; needs SMTP/SES/Postmark etc.
3. **`storage:link` not run** — avatar URLs are broken (404) on any fresh deployment.
4. **SQLite (`DB_CONNECTION=sqlite`)** — not suitable for concurrent production traffic; needs migration to MySQL/Postgres with a corresponding `.env` and connection-pool review.
5. **No `config/cors.php`** — API CORS policy is undefined/default; must be locked to known client origins.
6. **AI Assessment module is unimplemented** — if "AI Assessment" is part of the committed MVP scope, this is a full module build-out (no domain/infra/presentation code exists).
7. **Subscription module is unimplemented** — if monetization is required at public launch, this is also a full build-out (table exists, nothing else).
8. **No admin tooling** — account suspension/lifecycle, content moderation, and support operations have no interface.
9. **Gamification is incomplete** — `badges` and `xp_logs` tables are dead schema; if badges/XP history are part of the product pitch, they need implementation.

---

## 6. Beta Blockers (10–30 users)

The core learner loop — register → add child → select mission → run Hafazan session → murajaah review → dashboard — is **functionally complete and test-covered** (50/50 tests passing). Remaining items specifically for a small closed beta:

1. **Quran content seed is incomplete.** `SprintOneQuranSeeder` only seeds **3 surahs (112–114, Juz 30 closers)** — the current database has **0 surahs / 0 ayahs** until the seeder runs, and even then only 3 short surahs are available. Beta testers can only create missions/sessions against those 3 surahs. If the beta is meant to demonstrate broader Quran coverage, more surah/ayah data is needed (full Qur'an dataset import).
2. **Run `php artisan storage:link`** (and seed the DB) before handing the app to testers — otherwise avatar uploads silently produce broken image URLs.
3. **Password reset emails go to the log file only.** For real beta users to self-serve password resets, a real mailer (even a free-tier SMTP) needs to be configured — or testers need to be told resets are admin-assisted.
4. **No admin/support path** for account status changes (suspend/reactivate) if a beta tester needs to be locked out — currently DB-only.
5. **CORS/origin configuration** should be confirmed for whatever client (mobile app / web client) the 10–30 testers will use, since no `config/cors.php` currently exists.

Everything else (rate limiting, password reset flow itself, parent↔student conversion, soft-delete account closure, profile self-update, avatar upload mechanics, mission update/cancel, direct Bank Hafazan listing) is implemented and passing tests.

---

## 7. Recommended Next Milestone

Given the above, the highest-leverage next milestone is **"Beta Environment Readiness"**, distinct from further feature work:

1. Import a fuller Quran dataset (or explicitly scope the beta to Juz 30 / the 3 seeded surahs and communicate that to testers).
2. Stand up a real (even sandbox) mail driver for password reset.
3. Run `storage:link`, verify avatar upload end-to-end against a deployed instance.
4. Decide and configure `config/cors.php` for the beta client's origin.
5. Set `APP_ENV`/`APP_DEBUG` correctly for the beta host, and pick a real DB (Postgres/MySQL) if the beta host isn't purely local.
6. Defer AI Assessment and Subscription modules — both are 0% built and out of scope for a 10–30 user functional beta unless explicitly required by the beta's goals.
7. Defer Gamification badges/XP ledger — current `total_xp`/streak fields are sufficient for a beta dashboard; badges can follow post-beta feedback.
