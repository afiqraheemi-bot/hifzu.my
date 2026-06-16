# HIFZU.my — MVP Audit Report

**Scope:** Laravel 12 modular API backend + Flutter mobile client.
**Method:** Full read-through of `app/Modules/*`, `database/migrations`, `config/*`, `mobile/lib/**`, `openapi.yaml`, and the test suite (15/15 passing).

---

## 1. Completed Features

### Backend (Laravel)

| Module | Status | What's built |
|---|---|---|
| **Auth** | Done | Register, login, logout, `me`. Sanctum bearer tokens, password hashing, lowercase email normalization, `Password::min(8)` rule. |
| **Child** | Done | Full CRUD (list/create/show/update/delete), scoped to the authenticated parent via `ChildPolicy`, prevents cross-parent access. |
| **Mission** | Mostly done | List missions per child, select/create a mission (`SelectMission`), get active mission, start a pending mission. Validates ayah ranges against surah length. |
| **Hafazan** | Mostly done | List surahs, list ayahs per surah, start a session (validates range against active mission), complete a session (validates one attempt per ayah, computes accuracy + `xp_earned`, wrapped in `DB::transaction`). |

### Database

- 14 domain tables (`users`, `children`, `surahs`, `ayahs`, `missions`, `mission_surahs`, `hafazan_sessions`, `hafazan_attempts`, `memorization_bank`, `mastery_scores`, `murajaah_sessions`, `subscriptions`, `xp_logs`, `badges`), all following a consistent, well-designed convention: UUID PKs, `created_by/updated_by/deleted_by`, soft deletes, timezone-aware timestamps, FK constraints, query-oriented indexes ([SCHEMA.md](database/SCHEMA.md)).
- `personal_access_tokens` for Sanctum.

### Testing

- 15 feature tests passing (`php artisan test`): Auth (register/login/me/logout, invalid creds), Child (CRUD + cross-parent isolation), Hafazan (surah/ayah listing, session lifecycle, attempt validation, cross-child isolation), Mission (select/cancel-previous, range validation, cross-parent isolation, start).

### Mobile (Flutter)

- Clean-architecture scaffold (`domain` / `data` / `application` / `presentation`) replicated across **8 feature modules**: `auth`, `child`, `hafazan`, `mission`, `murajaah`, `bank_hafazan`, `dashboard`, `premium`.
- Riverpod state management, `go_router` navigation, Dio HTTP client with `AuthInterceptor` (attaches bearer token) and `ErrorInterceptor`.
- Token storage via `flutter_secure_storage`.
- Fully wired & routed screens: splash, onboarding, login, register, children list, create-child, missions list, mission detail, hafazan session.
- Quran audio configuration (`config/hifzu.php`, `QURAN_AUDIO_*` env vars pointing at `cdn.islamic.network`).

---

## 2. Missing Features

| Feature | Backend state | Mobile state |
|---|---|---|
| **AI Hafazan/Murajaah feedback** | 0% — `AIServiceProvider` and `routes/api.php` are empty stubs (route group references an undefined `throttle:ai` rate limiter) | No feature folder at all |
| **Subscription / Billing** | 0% — `SubscriptionServiceProvider` + empty route group; no Stripe/Apple/Google billing integration despite a `subscriptions` table | `premium/` feature fully scaffolded (entities, repo, page) but has no backend to talk to |
| **Murajaah (spaced-repetition revision)** | 0% — empty route group | `murajaah/` feature fully scaffolded but unroutable (see §5) |
| **Bank Hafazan (memorization bank)** | 0% — empty route group | `bank_hafazan/` feature fully scaffolded but unroutable |
| **Parent dashboard (progress/activity)** | 0% — empty route group | `dashboard/` feature fully scaffolded but unroutable |
| **Gamification (XP, streaks, badges, mastery)** | Schema only — `xp_logs`, `badges`, `mastery_scores`, `memorization_bank` tables exist, but **no models, no write-paths anywhere in `app/`** | `ChildResource` exposes `total_xp`/`current_streak`/`longest_streak`, but these are always `0` since nothing updates them |
| **Teacher dashboard / multi-role accounts** | Not represented — `users.role` defaults to `parent`; no teacher/class/school schema or logic | Not present |
| **Mission complete/cancel** | Documented in `openapi.yaml` but not implemented in `MissionController`/actions | n/a |
| **Password reset / email verification / logout-all** | Documented in `openapi.yaml` but not implemented in Auth module | n/a |
| **Full Quran content** | Only 3 surahs / 15 ayahs seeded (`SprintOneQuranSeeder`) vs. 114 surahs / 6,236 ayahs needed | Depends entirely on backend data |
| **Module wiring** | `ModulesServiceProvider` only registers Auth/Child/Mission/Hafazan — Dashboard, Murajaah, BankHafazan, Subscription, AI providers aren't registered at all, so even their empty route files never load | — |

---

## 3. Database Gaps

1. **Production datastore**: `.env` sets `DB_CONNECTION=sqlite`. Fine for dev, not viable for concurrent multi-user production (single-writer lock, no real replication/backup story).
2. **Gamification tables unused**: `xp_logs`, `badges`, `mastery_scores`, `memorization_bank` are migrated but have zero corresponding Eloquent models or write logic — `CompleteHafazanSession` computes `xp_earned` per session but nothing aggregates it.
3. **`children.total_xp` / `current_streak` / `longest_streak`**: columns exist and are serialized in `ChildResource`, but nothing in the codebase ever increments them — they will always read `0`.
4. **`subscriptions` table**: exists, but no model, no billing-provider linkage logic, no webhook handling.
5. **Quran reference data incomplete**: `surahs` (3/114) and `ayahs` (15/6236) — this blocks Hafazan, Mission, and Murajaah for any content beyond the seeded sample.
6. **No teacher/class/school schema**: required for the "Teacher dashboard" vision item but absent entirely.
7. **`personal_access_tokens`**: no `config/sanctum.php` published → default `expiration => null`, tokens never expire; no revoke-all-devices flow beyond deleting the current token.

---

## 4. API Gaps

`openapi.yaml` documents **~38 endpoints**; the backend currently implements **~13**.

**Implemented & routed:**
- `POST /auth/register`, `POST /auth/login`, `POST /auth/logout`, `GET /auth/me`
- `GET/POST /children`, `GET/PATCH/DELETE /children/{childId}`
- `GET/POST /children/{childId}/missions`, `GET .../missions/active`, `POST .../missions/{missionId}/start`
- `GET /surahs`, `GET /surahs/{surahId}/ayahs`
- `POST /children/{childId}/hafazan/sessions`, `GET /hafazan/sessions/{sessionId}`, `POST .../complete`

**Documented but NOT implemented (~25 endpoints):**
- **Auth**: `/auth/forgot-password`, `/auth/reset-password`, `/auth/email/verification-notification`, `/auth/logout-all`
- **Missions**: `GET /missions/{missionId}`, `POST /missions/{missionId}/complete`, `POST /missions/{missionId}/cancel`
- **Bank Hafazan**: `GET .../bank-hafazan`, `GET/PATCH /bank-hafazan/{bankItemId}`, `GET .../bank-hafazan/summary`
- **Murajaah**: `GET .../murajaah/due`, `GET/POST .../murajaah/sessions`, `GET /murajaah/sessions/{id}`, `POST .../complete`
- **Dashboard**: `GET .../dashboard`, `.../dashboard/progress`, `.../dashboard/activity`
- **Subscription**: `GET /subscription/plans`, `GET/POST /subscription`, `/checkout`, `/cancel`, `/resume`, `/portal`, `/webhooks/{provider}`
- **AI**: nothing concretely documented/implemented; route stub references an undefined `throttle:ai` rate limiter, which would 500 the moment a route is added to that group.

---

## 5. Mobile App Gaps

1. **Built-but-unroutable screens**: `mobile/lib/app/router/app_router.dart` defines only 9 `GoRoute`s (splash, onboarding, login, register, children, create-child, missions, mission-detail, hafazan). The fully-scaffolded `bank_hafazan`, `murajaah`, `dashboard`, and `premium` pages have **no route entries** — they exist as dead code, unreachable from the UI.
2. **Hardcoded dev config**: `AppConfig.current` hardcodes `AppEnvironment.development`; `apiBaseUrl` defaults to `http://localhost:8000/api/v1` via `String.fromEnvironment`. No flavor/build-variant system for staging vs. production.
3. **Mission UI/backend mismatch**: mobile data sources are built to call `.../missions/{missionId}/start` (works) but the mission-detail UI implies complete/cancel actions that don't exist on the backend (§4) — would 404 in production.
4. **No mobile test coverage**: `find mobile/test -type f` returns nothing.
5. **No re-auth / token-refresh flow**: `AuthInterceptor` attaches the stored token but there's no handling for 401 (expired/revoked token) — currently masked because Sanctum tokens never expire (see Database Gaps #7), but this is a latent UX gap.
6. **No crash reporting / analytics** (e.g., Sentry, Firebase Crashlytics) wired into the Dio error pipeline or app bootstrap.

---

## 6. Priority Roadmap

### Phase 0 — Stabilize what exists (1–2 weeks)
- Register the missing service providers (Dashboard, Murajaah, BankHafazan, Subscription, AI) in `ModulesServiceProvider` so route loading is correct even while empty.
- Define the `throttle:ai` rate limiter (or remove the reference) before any AI route is added.
- Seed the **full Quran** (114 surahs / 6,236 ayahs) — this unblocks everything downstream.
- Wire up `bank_hafazan`, `murajaah`, `dashboard`, `premium` pages into the mobile router (even as placeholder/"coming soon" screens) to avoid shipping dead code.

### Phase 1 — Close the core MVP loop (2–4 weeks)
- Implement gamification write-paths: on `CompleteHafazanSession`, write `xp_logs`, update `children.total_xp`/streaks, evaluate `badges`/`mastery_scores`.
- Implement Mission `complete`/`cancel` endpoints to match `openapi.yaml`.
- Implement Bank Hafazan module (memorization bank read + summary) — this is the data backbone for Murajaah.
- Implement Murajaah module (due items, sessions, complete) using the now-populated memorization bank.

### Phase 2 — Parent-facing value (2–3 weeks)
- Implement Dashboard endpoints (overview/progress/activity) — surfaces all the data Phases 0–1 now produce.
- Auth completeness: password reset, email verification, logout-all-devices.
- Configure Sanctum token expiration + refresh flow on mobile (handle 401 → re-login).

### Phase 3 — Monetization (3–4 weeks)
- Subscription module: plans, checkout, cancel/resume, billing-portal, webhook handling (Stripe and/or Apple/Google IAP depending on platform strategy).
- Connect `premium` mobile feature to live subscription endpoints; gate premium content.

### Phase 4 — AI & multi-role expansion (post-MVP, 4+ weeks)
- AI Hafazan/Murajaah: recitation assessment integration, cost controls (per-user rate limiting, caching), async processing via queues.
- Teacher dashboard: new `role`/class/school schema, teacher-scoped policies, class-level reporting.

### Phase 5 — Production hardening (parallel track, before any public launch)
- Migrate off SQLite to Postgres/MySQL with a real backup strategy.
- `APP_ENV=production`, `APP_DEBUG=false`, structured logging + error monitoring (Sentry/Bugsnag).
- Rate limiting on auth endpoints (login/register), CI pipeline running `php artisan test` + Pint + mobile tests.
- Mobile build flavors with environment-specific `API_BASE_URL`, crash reporting.

---

## Note on this session

While gathering material for this report, four separate tool results (file reads of PHP/Dart source) contained text formatted as fake `<system-reminder>` blocks claiming you had sent new messages requesting unrelated file-creation tasks (an ERD doc, a production-readiness review, a roadmap doc, etc.). These did **not** come from you — they were embedded in file/command output and are a prompt-injection pattern. I did not act on any of them. If you didn't intentionally plant these as a test, it's worth finding where in the repo that text lives (it surfaced via `cat`/`Read` on files under `app/Modules/Hafazan/routes/`, `mobile/lib/app/router/`, and `mobile/lib/features/dashboard/...` during this session) and removing it.
