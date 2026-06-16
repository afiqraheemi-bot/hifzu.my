# Hifzu — Architecture Risk Assessment

**Perspective:** Principal Software Architect review of the full codebase
(`app/Modules/**`, `database/**`, `config/**`, `bootstrap/app.php`, `mobile/lib/**`,
`.env`, `composer.json`, `pubspec.yaml`) against a target of **100,000 users**
on **Laravel 12 + PostgreSQL + Redis** (backend) and **Flutter** (mobile).

No code was changed as part of this review.

---

## How to read this

Each item has:
- **Severity** — Critical / High / Medium / Low, calibrated to the 100k-user target, not current dev state.
- **Impact** — what breaks, and when.
- **Recommendation** — the smallest change that removes or contains the risk.

---

## 1. Architectural Risks

### 1.1 Module boundaries are convention-only, not enforced
**Severity: Medium**
`app/Modules/Dashboard/Infrastructure/Repositories/EloquentDashboardRepository.php`
directly imports and queries Eloquent models from `BankHafazan`, `Hafazan`, and
`Mission` modules. The DDD folder structure (`Domain/Application/Infrastructure/Presentation`)
signals module isolation, but nothing enforces it.
**Impact:** Modules cannot be safely refactored or extracted into separate
services later; a change to `HafazanAttempt`'s schema can silently break
Dashboard.
**Recommendation:** Define read-model interfaces per module (e.g., a
`ChildProgressQuery` port owned by each module, consumed by Dashboard) and
add an architecture test (deptrac/phpat) that fails on cross-module model
imports.

### 1.2 Dangling `throttle:ai` rate limiter is a latent landmine
**Severity: Medium (becomes High the moment AI ships)**
`app/Modules/AI/routes/api.php` references `throttle:ai`, which is defined
nowhere (`bootstrap/app.php`'s middleware closure is empty). The provider is
currently unregistered, so this is dormant.
**Impact:** The first PR that registers `AIServiceProvider` and adds a route
will 500 on every request to that route in production unless the limiter is
defined first.
**Recommendation:** Define a placeholder `RateLimiter::for('ai', ...)` now in
`AppServiceProvider::boot()`, or remove the reference until AI is scoped.

### 1.3 Completion logic is synchronous, monolithic, and duplicated
**Severity: Medium**
`CompleteHafazanSession` and `CompleteMurajaahSession` both run: per-ayah
attempt validation → `ReviewMemorizationBankEntry` (spaced repetition) per
ayah → `RecordChildProgress` (XP/streak) — all inline, in one
`DB::transaction`, with ~90% overlapping logic and only the XP multiplier
differing.
**Impact:** Every future "on session completed" feature (badges, XP audit
log, mastery recompute, notifications) gets bolted onto these two action
classes, growing an unbounded transaction; bug fixes must be applied twice.
**Recommendation:** Introduce a `SessionCompleted` domain event dispatched at
the end of each transaction, with queued listeners for new side effects —
this also sets up the queue-offload fix in Scalability §2.5.

### 1.4 `children.user_id` assumes one rigid parent→child ownership model
**Severity: Medium now, High if Teen/Adult modes ship without this**
Every policy (`ChildPolicy`, `MissionPolicy`, `HafazanSessionPolicy`,
`MurajaahSessionPolicy`) and `children.user_id` (non-nullable FK) assume
"exactly one owning parent account, child has no login of its own." This is
exactly the constraint the in-progress Junior/Teen/Adult architecture review
is evaluating.
**Impact:** Retrofitting "Teen (parent optional)" / "Adult (self-managed)"
after `children`/`missions`/`hafazan_sessions`/etc. have real data requires a
breaking migration + backfill across every audit-column FK.
**Recommendation:** Land the minimal schema change (nullable
`guardian_user_id` / `account_user_id` on `children`, generalized policy
ownership check) **before** the dataset grows — this is the cheapest point in
the project's life to do it.

### 1.5 No background job architecture despite queue infrastructure existing
**Severity: Medium**
`jobs`, `job_batches`, `failed_jobs` tables are migrated (Laravel defaults),
but `QUEUE_CONNECTION=database` and nothing is ever dispatched. All XP,
streak, and spaced-repetition writes happen synchronously in the request.
**Impact:** No way to smooth load spikes, retry failed side effects
independently, or add slow operations (AI scoring, push notifications)
without blocking the user-facing response.
**Recommendation:** Establish the queue pattern now with one low-stakes job
(e.g., a notification or badge-evaluation listener from §1.3) before the
pattern is needed for something critical.

### 1.6 No contract test between `openapi.yaml` and implemented routes
**Severity: Low-Medium**
`openapi.yaml` documents ~52 operations; `docs/IMPLEMENTATION_STATUS.md`
shows roughly half are implemented. Nothing verifies the two stay in sync.
**Impact:** Mobile codegen/contracts drift silently from the backend;
undocumented or missing endpoints surface only at integration time.
**Recommendation:** Add a CI check diffing the Laravel route list against
`openapi.yaml` operationIds.

### 1.7 Mobile: 4 of 8 feature modules are fully built but unrouted dead code
**Severity: Low-Medium**
`mobile/lib/app/router/app_router.dart` wires 9 routes; `bank_hafazan`,
`murajaah`, `dashboard`, and `premium` feature folders (domain/data/
application/presentation, per `MVP_AUDIT.md`) exist but are unreachable.
**Impact:** Dead code increases bundle size and bit-rots — it won't be
exercised by manual QA and may not compile against the live backend by the
time it's wired up.
**Recommendation:** Wire each feature into the router as its backend
endpoints land (tracks directly with `docs/HIFZU_NEXT_SPRINT.md` Sprint 2),
or remove until ready.

### 1.8 Mobile config is hardcoded to development
**Severity: Medium**
`AppConfig.current` hardcodes `AppEnvironment.development`; `apiBaseUrl`
defaults to `http://localhost:8000/api/v1`.
**Impact:** No way to produce a staging/production build without source
changes — blocks any CI/CD release pipeline and risks shipping a
dev-pointed build to the store.
**Recommendation:** Move to Flutter build flavors / `--dart-define` before
the first store submission.

### 1.9 `users.role` / `status` are unenumerated magic strings
**Severity: Low-Medium**
`'parent'`, `'active'`, etc. are repeated as raw strings across 4+ policy
classes and the user repository, with no PHP enum.
**Impact:** A typo (`'parnet'`) silently fails authorization instead of
erroring; no refactor/autocomplete support. Compounds with §1.4 — adding a
`'student'` role for Junior/Teen/Adult modes touches every one of these
strings.
**Recommendation:** Introduce native PHP enums (`UserRole`, `UserStatus`)
with Laravel enum casts; bundle with the §1.4 work.

### 1.10 No architectural lint enforcing DDD layering
**Severity: Low**
The `Domain/Application/Infrastructure/Presentation` layering is consistent
today by discipline alone — nothing fails a build if a controller queries
Eloquent directly or a Domain class depends on Infrastructure.
**Impact:** As contributors increase, layering violations creep in silently.
**Recommendation:** Add a Pest/PHPUnit architecture test or `deptrac` config
asserting allowed dependency directions between layers.

---

## 2. Scalability Risks (target: 100,000 users)

### 2.1 Production datastore is SQLite
**Severity: Critical**
`.env`: `DB_CONNECTION=sqlite`. The schema (`database/SCHEMA.md`) is designed
for Postgres (UUID PKs, `timestamptz`), but the running configuration is
SQLite's single-writer, file-locked engine.
**Impact:** This is a hard concurrency ceiling, not a tuning problem —
concurrent session completions from multiple parents will produce
lock-timeout errors well before 100k users, likely well before 1,000.
**Recommendation:** Stand up Postgres for local/staging now. Since migrations
are already Postgres-shaped, this is purely an environment/config change —
cheapest fix in the entire assessment, and the most urgent.

### 2.2 Redis is provisioned in `.env` but used for nothing
**Severity: High**
`REDIS_HOST`/`REDIS_PORT`/`REDIS_CLIENT` are set, but
`CACHE_STORE=database`, `QUEUE_CONNECTION=database`,
`SESSION_DRIVER=database` — every cache read, queue pop, and session lookup
is a SQL query against the same database as domain data.
**Impact:** At scale, `cache`/`sessions`/`jobs` tables become some of the
hottest tables, competing with `children`/`hafazan_sessions`/etc. for the
same connection pool and disk IO.
**Recommendation:** Point `CACHE_STORE`, `QUEUE_CONNECTION`, and
`SESSION_DRIVER` at `redis` — config-only change, immediate relief.

### 2.3 Dashboard aggregation queries are uncached `DISTINCT COUNT` scans
**Severity: High**
`EloquentDashboardRepository::memorizedVerseCount()` and
`activeMissionProgress()` run `whereHas(...)->distinct()->count('ayah_id')`
over `hafazan_attempts` on every dashboard load, with no caching.
**Impact:** `hafazan_attempts` grows ~3-20 rows per completed session. At
100k active children doing daily sessions, this table reaches tens of
millions of rows within a year. `DISTINCT COUNT` via a `whereHas` join is the
exact shape of query that degrades badly at that volume — and Dashboard is
the screen parents check most often (per `mobile-ux.md`), so it's the
endpoint most likely to be perceived as "the app is slow."
**Recommendation:** Maintain a denormalized counter (e.g.
`children.memorized_ayah_count`) updated incrementally inside
`RecordChildProgress`, the same way `total_xp`/streaks already are. Add a
composite index `(session_id, result, ayah_id)` as an interim mitigation.

### 2.4 `memorization_bank` due-queue and future batch jobs lack a partitioning story
**Severity: Medium-High**
Each child accumulates up to ~6,236 `memorization_bank` rows (one per ayah).
At 100k children × even 200 memorized ayahs average = ~20M rows. The due
query `(child_id, next_revision_at)` is indexed (per `MURAJAAH_ENGINE.md`),
but any future cross-child batch job (streak-decay sweep, notification
trigger, mastery recompute) has no batching/partitioning plan.
**Impact:** A naive "for all children, do X" scheduled command becomes a
full-table scan at this volume.
**Recommendation:** When the first cross-child scheduled job is built,
chunk by `child_id` ranges (`chunkById`) from day one; seed ~1M synthetic
`memorization_bank` rows in a load-test environment to validate query plans
before they matter in production.

### 2.5 Synchronous per-session completion transactions don't offload work
**Severity: Medium**
Completion (§1.3/§1.5) runs N spaced-repetition recomputes + 1 progress
update inline. Per-child this is fine (one child completes one session at a
time), but every future "and also do X" (badges, notifications, AI scoring)
added to this path directly increases p99 latency for the core "complete
session" action — the single most frequent write in the app.
**Impact:** The core loop's latency becomes a function of how many features
have been bolted onto session completion, not of the spaced-repetition
calculation itself.
**Recommendation:** Once §1.5's queue pattern exists, keep only the
spaced-repetition + XP/streak update (the data the *next* screen needs
immediately) synchronous; move everything else to queued listeners.

### 2.6 No caching on static, high-QPS Quran reference data
**Severity: Medium**
`/surahs` and `/surahs/{id}/ayahs` serve effectively static reference data
(114 surahs / 6,236 ayahs once fully seeded — currently only 3/15) but are
queried fresh every request.
**Impact:** At 100k users, these become some of the highest-QPS endpoints
for data that changes essentially never.
**Recommendation:** Cache in Redis with a long TTL, invalidated on reseed —
trivial once §2.2 lands.

### 2.7 Sanctum tokens never expire and are never pruned
**Severity: Medium**
No `config/sanctum.php` published → default `expiration => null`. No
`logout-all`, no token-cleanup command.
**Impact:** At 100k users × multiple devices over time (lost phones,
reinstalls), `personal_access_tokens` grows unbounded with dead tokens,
adding overhead to every `auth:sanctum` request.
**Recommendation:** Publish `config/sanctum.php` with a real expiration;
add a scheduled `php artisan sanctum:prune-expired` (built-in) once
expiration is set.

### 2.8 Quran content seed (3/114 surahs, 15/6,236 ayahs) makes current query plans unvalidated
**Severity: Medium**
Every index decision across Hafazan/Mission/Murajaah/BankHafazan has been
validated against ~15 rows of reference data.
**Impact:** Index effectiveness, join cardinality estimates, and pagination
behavior at the real 6,236-ayah scale are unknown until the full Quran is
seeded — by which point real user data will already be flowing in.
**Recommendation:** Seed the full Quran in a staging environment and re-run
`EXPLAIN` on the hot queries (due-queue, dashboard aggregates, ayah listing)
before the 100k-user milestone.

### 2.9 Mobile has no offline cache / retry backoff
**Severity: Medium**
No local DB (e.g., `drift`/`sqflite`) for Quran reference data or session
queueing; `mobile-ux.md` specifies "Continue Offline" / "Retry Sync" UX that
isn't backed by an offline layer per `HIFZU_GAP_ANALYSIS.md`.
**Impact:** Every client depends on live connectivity; a connectivity
recovery event (e.g., after a regional outage) causes many clients to retry
simultaneously with no backoff, amplifying load exactly when the backend is
most stressed.
**Recommendation:** Add local caching for Quran reference data and an
offline session queue with exponential backoff in the Dio error
interceptor — addresses both the UX spec gap and the thundering-herd risk.

### 2.10 Session and file storage are not horizontally-scalable by default
**Severity: Medium**
`SESSION_DRIVER=database` (fixed once §2.2 lands → `redis`) and
`FILESYSTEM_DISK=local` — if avatars or other uploads are added, local disk
storage breaks across multiple app server instances.
**Impact:** Horizontal scaling (required to serve 100k users) needs shared
session/file state.
**Recommendation:** Move sessions to Redis (§2.2) and configure `s3` (or
S3-compatible) filesystem disk before introducing any file-upload feature
(e.g., `children.avatar_url`).

---

## 3. Security Risks

### 3.1 No API rate limiting anywhere
**Severity: High**
`bootstrap/app.php`'s middleware closure is empty; grep confirms no
`RateLimiter::for()` definitions exist anywhere in the codebase.
`/auth/login` and `/auth/register` are completely unthrottled.
**Impact:** Credential-stuffing against `/auth/login` and automated
registration spam against `/auth/register` are both currently unmitigated.
**Recommendation:** Define `RateLimiter::for('login', ...)` and a general API
limiter in `AppServiceProvider::boot()`, applied via middleware in
`bootstrap/app.php`, before any public launch. This is the same fix location
as §1.2's `throttle:ai` landmine — worth doing together.

### 3.2 Sanctum tokens never expire, no revocation-all
**Severity: High**
Combines Scalability §2.7 with a security dimension: a stolen/leaked token
(device theft, backup extraction) remains valid indefinitely, and the user
has no `/auth/logout-all` to invalidate it.
**Impact:** Token compromise = permanent compromise until detected.
**Recommendation:** Set token expiration + implement `logout-all` (already
P2 in `docs/HIFZU_NEXT_SPRINT.md`).

### 3.3 No password recovery path
**Severity: High**
`/auth/forgot-password` / `/auth/reset-password` unimplemented (confirmed
across `IMPLEMENTATION_STATUS.md`, `HIFZU_GAP_ANALYSIS.md`).
**Impact:** Beyond UX, absence of recovery often pushes users toward weak,
reused passwords — a security anti-pattern that compounds with §3.1's lack
of brute-force protection.
**Recommendation:** Already P0 in `docs/HIFZU_NEXT_SPRINT.md` — implement via
Laravel's built-in `PasswordBroker`.

### 3.4 `.env` ships with `APP_DEBUG=true` / `LOG_LEVEL=debug`
**Severity: Critical if carried to production, Low currently**
If this dev configuration pattern is reused for a production deploy (a
common operational mistake), Laravel's debug error page discloses stack
traces, file paths, and `.env` values (including DB credentials) on any
unhandled exception.
**Impact:** Full environment disclosure via a single triggered 500.
**Recommendation:** Add a deploy-time/CI assertion that `APP_ENV=production`
implies `APP_DEBUG=false`; document the required production `.env`
overrides explicitly (don't rely on memory).

### 3.5 No email verification enforcement
**Severity: Medium**
`users.email_verified_at` exists but `/auth/email/verification-notification`
is unimplemented; nothing gates any action on `hasVerifiedEmail()`.
**Impact:** Combined with §3.1 (no rate limiting), unverified disposable
accounts can be created freely — relevant once Subscription gating exists
(free-tier farming).
**Recommendation:** Implement verification; decide which actions require it
(at minimum, anything touching Subscription later).

### 3.6 Authorization rules are duplicated, hand-rolled, magic-string logic
**Severity: Medium**
`ChildPolicy`, `MissionPolicy`, `HafazanSessionPolicy`, `MurajaahSessionPolicy`
all repeat: `$user->role === 'parent' && $user->status === 'active' && $child->user_id === $user->id`
(or the session-relation equivalent), independently.
**Impact:** A future change to the ownership rule (e.g., the Junior/Teen/
Adult work under review, §1.4) must be replicated correctly across every
policy. A missed file is a silent authorization bypass — and Bank Hafazan,
Dashboard, and AI policies are all still to be written (Sprint 2).
**Recommendation:** Extract a shared `userOwnsChild(User, Child): bool`
helper (trait or base policy) used by every child-scoped policy; add one
test asserting *every* policy denies cross-parent access, parameterized over
all policy classes.

### 3.7 Future Subscription webhook endpoints have no documented auth model
**Severity: Medium (latent)**
`app/Modules/Subscription/routes/api.php` is an empty group with **no**
middleware specified — not even `auth:sanctum`. When
`/subscription/webhooks/{provider}` is implemented (Stripe/Billplz/ToyibPay
per `openapi.yaml`), it must explicitly NOT use `auth:sanctum` (webhooks
aren't user-authenticated) but MUST verify provider signatures — and nothing
currently documents this distinction.
**Impact:** A naive implementation either breaks webhooks (wrongly requiring
user auth) or accepts forged "subscription activated" payloads (no signature
check).
**Recommendation:** When scoping Subscription, write signature verification
into the spec as a named requirement, separate from `auth:sanctum`.

### 3.8 CORS policy unverified against production origins
**Severity: Low-Medium**
Not inspected in depth in this pass, but no evidence of a reviewed
`config/cors.php` allowlist; mobile dev points at `localhost:8000`.
**Impact:** An overly permissive CORS policy is low-risk for bearer-token
mobile clients but becomes relevant the moment any browser-based surface
(admin panel, web dashboard) is added.
**Recommendation:** Audit `config/cors.php` against real origins before any
web-facing surface ships.

### 3.9 Children's PII has no field-level protection beyond audit columns
**Severity: Medium**
`children.date_of_birth`, `avatar_url`, `name`, plus parent `email`/`phone`,
are stored in plaintext with only `created_by`/`updated_by`/`deleted_by`
audit trails — no field-level encryption.
**Impact:** A database compromise exposes children's identifying and
learning-behavior data directly. Depending on target jurisdictions, this has
COPPA/GDPR-K/Malaysian PDPA implications for an app explicitly aimed at
children.
**Recommendation:** Before scaling, do a data-classification pass; at
minimum apply Laravel's `encrypted` cast to `date_of_birth`, and define a
retention/deletion policy that uses the existing soft-delete trail.

### 3.10 No logging/alerting on repeated authorization failures
**Severity: Low-Medium**
Policies correctly return `403`/`404` (note: `ChildPolicy` returns `404` for
cross-parent access, which is good practice against enumeration), but
nothing logs or rate-limits a pattern of repeated denials from one
token/IP.
**Impact:** UUID-based IDs make blind enumeration hard, but a leaked/guessed
ID being probed repeatedly generates no signal.
**Recommendation:** Add structured logging on policy denials; pair with
§3.1's rate limiting to throttle/alert on enumeration patterns.

---

## 4. Maintainability Risks

### 4.1 No CI pipeline
**Severity: High**
No `.github/workflows` (or equivalent) exists. The 25-test PHP suite and the
(currently nonexistent) Flutter test suite run only on demand, locally.
**Impact:** Regressions merge silently; "tests pass on my machine" is the
only gate as the team grows.
**Recommendation:** Add a GitHub Actions workflow running `php artisan test`
+ Pint on every PR now; extend to `flutter test`/`flutter analyze` once
mobile tests exist (§4.8).

### 4.2 No test coverage tooling
**Severity: Medium**
Neither Xdebug nor PCOV is installed — `php artisan test --coverage` cannot
run. 25 passing tests is reassuring but coverage is unmeasured.
**Impact:** Untested branches (policy denials, `SpacedRepetitionEngine` edge
cases) can ship bugs invisibly.
**Recommendation:** Install PCOV in CI (cheap); set an initial coverage floor
and ratchet it up over time.

### 4.3 Near-duplicate completion logic (cross-ref §1.3)
**Severity: Medium**
Same root cause as Architectural §1.3, viewed from a maintenance angle: two
classes implementing "validate one attempt per ayah, aggregate accuracy,
compute XP" with only the multiplier differing.
**Impact:** Every fix to this validation logic must be applied twice (soon
three times, per the documented "weak ayah drill" future entry point).
**Recommendation:** Extract a shared `SessionCompletionService` when the
third call site is added — don't abstract prematurely for two, but this is
the trigger condition to watch for.

### 4.4 `database/SCHEMA.md` is already out of date
**Severity: Low-Medium**
`memorization_bank.interval_days` was added via a follow-up migration
(`2026_06_15_000001_add_interval_days_to_memorization_bank_table`) and isn't
reflected in `SCHEMA.md`'s table definition.
**Impact:** Documentation drift compounds with every undocumented migration;
new contributors (human or AI) get an incomplete picture from the
"source of truth" doc.
**Recommendation:** Either generate schema docs from migrations/introspection,
or add a CI check that fails when migrations add columns not reflected in
`SCHEMA.md`.

### 4.5 Multiple overlapping status/audit docs with inconsistent snapshots
**Severity: Low-Medium**
Root-level `MVP_AUDIT.md` and `HIFZU_GAP_ANALYSIS.md` (15 tests passing,
Murajaah/Dashboard/BankHafazan "0% implemented") and this session's
`docs/IMPLEMENTATION_STATUS.md` (25 tests passing, Murajaah complete,
Dashboard partial, BankHafazan domain built) describe **materially different
states of the same codebase**, with no timestamps indicating which is
current.
**Impact:** A new contributor or future AI session reading the root-level
docs first gets an outdated picture; conflicting "ground truth" documents
erode trust in all of them.
**Recommendation:** Consolidate on `docs/IMPLEMENTATION_STATUS.md` as the
single living status doc; archive or clearly date-stamp the root-level
audits (or delete them now that their findings are superseded).

### 4.6 Two unregistered empty module stubs with no tracking link
**Severity: Low**
`AIServiceProvider` and `SubscriptionServiceProvider` are empty,
unregistered, and carry no comment/issue link explaining their state or
pointing to `docs/HIFZU_NEXT_SPRINT.md`.
**Impact:** A future developer registers one without context and hits the
`throttle:ai` landmine (§1.2/§3.1) or the missing-webhook-auth gap (§3.7)
with no signal it was known in advance.
**Recommendation:** Add a one-line comment in each stub pointing to the
relevant `docs/` section.

### 4.7 `users.role`/`status` magic strings (cross-ref §1.9)
**Severity: Low-Medium**
Same issue as Architectural §1.9, from a maintenance lens: no enum means no
compiler/IDE support for the ~6 role/status checks scattered across the
codebase.
**Impact:** Refactoring authorization (needed for §1.4's Junior/Teen/Adult
work) is higher-risk without type safety.
**Recommendation:** Bundle PHP enum introduction with the §1.4 ownership
refactor — same files change either way.

### 4.8 Mobile has zero test coverage
**Severity: Medium**
`mobile/test` is empty across 8 feature modules, each with a full
domain/data/application/presentation split — the architecture's main
testability benefit is unrealized.
**Impact:** Riverpod providers, repositories, and data mappers can regress
silently.
**Recommendation:** Start with unit tests for data-layer mappers (highest
historical bug density) and widget tests for the 4 features as they're
wired into the router (Sprint 2+).

### 4.9 Mobile config duplication (cross-ref §1.8)
**Severity: Medium**
Same root cause as Architectural §1.8 — hardcoded `AppConfig.current` —
viewed as a maintenance cost: every environment switch is a manual code
edit + rebuild rather than a build flag.
**Impact:** Error-prone, manual release process.
**Recommendation:** Flutter flavors / `--dart-define` (same fix as §1.8).

### 4.10 No static analysis (PHPStan/Larastan) in the toolchain
**Severity: Low**
No evidence of `phpstan`/`larastan` in `composer.json` dev dependencies or
any CI (which doesn't exist, §4.1) to run it.
**Impact:** Type-safety issues across module boundaries (§1.1) rely entirely
on PHPUnit/Pest coverage, which is itself unmeasured (§4.2).
**Recommendation:** Add Larastan at a moderate level alongside the CI setup
in §4.1 — natural to introduce together.

---

## Cross-Cutting Priorities (do these first)

These five items each show up in multiple categories above and represent the
highest-leverage fixes — mostly **configuration changes**, not feature work:

1. **Switch `.env` to Postgres** (2.1) — eliminates the only *Critical*
   scalability blocker; migrations are already shaped for it.
2. **Point cache/queue/session at Redis** (2.2, 2.7, 2.10) — config-only,
   unlocks caching (2.3, 2.6) and the queue pattern (1.5, 2.5).
3. **Add rate limiting + fix the `throttle:ai` reference together** (1.2,
   3.1) — same `AppServiceProvider`/`bootstrap/app.php` change.
4. **Land the Junior/Teen/Adult schema change now** (1.4) — cheapest before
   `children` and its dependents have real data; unblocks the enum cleanup
   (1.9, 4.7) and policy deduplication (3.6) as one coordinated change.
5. **Stand up CI** (4.1) — every other fix above benefits from a gate that
   catches regressions automatically.
