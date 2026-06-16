# HIFZU.my — Gap Analysis

**Sources compared:**
- *Existing implementation*: `app/Modules/**`, `database/migrations/**`, `mobile/lib/**`, `tests/**` (verified by reading code and running `php artisan test`, `php artisan tinker`).
- *Planned architecture*: `openapi.yaml` (API contract, 38 endpoints), `database/SCHEMA.md` (final 14-table domain schema), `hifzu-mobile-ux.md` + `mobile-ux.md` (screen/flow specs), `mobile/docs/POST_LOGIN_ONBOARDING.md`.

> Note: `app/Modules/AI` exists in the codebase but is **not referenced anywhere** in `openapi.yaml` or either UX doc. It's treated below as an unscoped/exploratory module, not part of the documented MVP contract — effort isn't estimated until it's specified.

---

## 1. Existing Implementation

| Layer | What's built |
|---|---|
| **Auth module** | Register, login, logout, `me` via Sanctum bearer tokens. Email normalization, `Password::min(8)`. |
| **Child module** | Full CRUD, parent-scoped via `ChildPolicy`, cross-parent access blocked and tested. |
| **Mission module** | List, select/create (validates ayah range vs. surah), get active, start. Selecting a new mission cancels the previous active one. |
| **Hafazan module** | List surahs, list ayahs (with range filter), start session (validated against active mission range), complete session (per-ayah attempt validation, accuracy calc, `xp_earned` calc, wrapped in `DB::transaction`). |
| **Database** | All 14 domain tables from `SCHEMA.md` are migrated: `users`, `children`, `surahs`, `ayahs`, `missions`, `mission_surahs`, `hafazan_sessions`, `hafazan_attempts`, `memorization_bank`, `mastery_scores`, `murajaah_sessions`, `subscriptions`, `xp_logs`, `badges` — plus `personal_access_tokens`. |
| **Mobile** | Riverpod + go_router + Dio scaffold. 8 feature folders (`auth`, `child`, `mission`, `hafazan`, `bank_hafazan`, `murajaah`, `dashboard`, `premium`) each with domain/data/application/presentation layers. 9 routes wired: splash, onboarding, login, register, children, create-child, missions, mission-detail, hafazan. Secure token storage. |
| **Tests** | 15 feature tests passing (Auth, Child, Hafazan, Mission). |

---

## 2. Planned Architecture (per openapi.yaml / SCHEMA.md / UX docs)

- **Modules**: Auth, Child, Mission, Hafazan, Bank Hafazan, Murajaah, Dashboard (Parent), Subscription/Premium, plus a cross-cutting **Gamification** layer (XP logs, badges, mastery scores) driven by Hafazan/Murajaah completion.
- **API surface**: ~38 endpoints across those modules (`openapi.yaml`).
- **Mobile flows** (`mobile-ux.md` / `hifzu-mobile-ux.md`): Splash → Onboarding → Login → Create Child → Pick Mission → Home → Hafazan (setup/session/result) → Bank Hafazan → Murajaah (queue/session/result) → Dashboard (Parent Gate + Parent Dashboard) → Premium.
- **Payments**: multi-provider — `stripe`, `billplz`, `toyibpay` (Malaysian gateways), via signed webhooks at `/subscription/webhooks/{provider}`.
- **Gamification model**: XP for effort/completion (not knowledge), recoverable streaks, milestone badges, a weighted Mastery Score (Hafazan accuracy 35% / retention 35% / Murajaah consistency 20% / error trend 10%) with 5 mastery levels.
- **Out of current spec**: "AI module" (code stub only, no contract/UX backing). "Teacher dashboard" is **not** part of any planning document found in the repo.

---

## 3. Missing Modules (backend)

| Module | Current state | Gap |
|---|---|---|
| **Bank Hafazan** | `BankHafazanServiceProvider` + empty route group, not registered in `ModulesServiceProvider` | No model/repository/actions/controller for `memorization_bank` table |
| **Murajaah** | `MurajaahServiceProvider` + empty route group, not registered | No model/repository/actions/controller for `murajaah_sessions`; no spaced-repetition scheduling logic (`next_revision_at`, `ease_factor` columns exist but unused) |
| **Dashboard (Parent)** | `DashboardServiceProvider` + empty route group, not registered | No aggregation queries for overview/progress/activity |
| **Subscription/Premium** | `SubscriptionServiceProvider` + empty route group, not registered | No `Subscription` model, no payment gateway integration (Stripe/Billplz/ToyibPay), no webhook handler, no plans catalog |
| **Gamification engine** | Schema only (`xp_logs`, `badges`, `mastery_scores`) | No `XpLog`/`Badge`/`MasteryScore` models; nothing writes XP, updates `children.total_xp`/streaks, awards badges, or computes mastery on session completion |
| **Mission (partial)** | Select/active/start implemented | `complete` and `cancel` actions + single-mission `GET` documented but not implemented |
| **Auth (partial)** | Register/login/logout/me implemented | Password reset, email verification, logout-all-devices documented but not implemented |
| **Hafazan (partial)** | Start/show/complete implemented | `PATCH`/`DELETE` on an unfinished session (update range, soft-delete) documented but not implemented |
| **AI module** | Empty `AIServiceProvider`, route stub references undefined `throttle:ai` limiter, not registered | No product spec exists — needs scoping before estimation |

---

## 4. Missing APIs

`openapi.yaml` documents ~38 endpoints; ~13 are implemented. The ~25 gaps:

| Method | Path | Module |
|---|---|---|
| POST | `/auth/forgot-password` | Auth |
| POST | `/auth/reset-password` | Auth |
| POST | `/auth/email/verification-notification` | Auth |
| POST | `/auth/logout-all` | Auth |
| GET | `/missions/{missionId}` | Mission |
| POST | `/missions/{missionId}/complete` | Mission |
| POST | `/missions/{missionId}/cancel` | Mission |
| PATCH | `/hafazan/sessions/{sessionId}` | Hafazan |
| DELETE | `/hafazan/sessions/{sessionId}` | Hafazan |
| GET | `/children/{childId}/bank-hafazan` | Bank Hafazan |
| GET | `/bank-hafazan/{bankItemId}` | Bank Hafazan |
| PATCH | `/bank-hafazan/{bankItemId}` | Bank Hafazan |
| GET | `/children/{childId}/bank-hafazan/summary` | Bank Hafazan |
| GET | `/children/{childId}/murajaah/due` | Murajaah |
| GET | `/children/{childId}/murajaah/sessions` | Murajaah |
| POST | `/children/{childId}/murajaah/sessions` | Murajaah |
| GET | `/murajaah/sessions/{sessionId}` | Murajaah |
| PATCH | `/murajaah/sessions/{sessionId}` | Murajaah |
| DELETE | `/murajaah/sessions/{sessionId}` | Murajaah |
| POST | `/murajaah/sessions/{sessionId}/complete` | Murajaah |
| GET | `/children/{childId}/dashboard` | Dashboard |
| GET | `/children/{childId}/dashboard/progress` | Dashboard |
| GET | `/children/{childId}/dashboard/activity` | Dashboard |
| GET | `/subscription/plans` | Subscription |
| GET | `/subscription` | Subscription |
| POST | `/subscription/checkout` | Subscription |
| POST | `/subscription/cancel` | Subscription |
| POST | `/subscription/resume` | Subscription |
| POST | `/subscription/portal` | Subscription |
| POST | `/subscription/webhooks/{provider}` | Subscription |

---

## 5. Missing Database Tables

**The 14-table domain schema is structurally complete** — every table in `SCHEMA.md` already has a migration. The gap is entirely at the **model/repository/business-logic layer**, not schema:

| Table | Migration exists? | Model/repository exists? |
|---|---|---|
| `memorization_bank` | Yes | No |
| `mastery_scores` | Yes | No |
| `murajaah_sessions` | Yes | No |
| `subscriptions` | Yes | No |
| `xp_logs` | Yes | No |
| `badges` | Yes | No |

**Tables implied by the spec but not yet migrated at all:**

| Table (proposed) | Why it's needed | Source |
|---|---|---|
| `subscription_plans` (or seeded config) | `GET /subscription/plans` returns a `Plan` schema (code, price, interval, features) — no catalog table exists; could be a config/seeder instead of a table | `openapi.yaml` `Plan` schema |
| `notification_preferences` | UX spec: "Parent chooses reminder time and frequency"; default one daily reminder, respects school/sleep hours | `hifzu-mobile-ux.md` § Notifications |

---

## 6. Missing Mobile Integrations

| Gap | Detail |
|---|---|
| **Unrouted feature pages** | `bank_hafazan`, `murajaah`, `dashboard`, `premium` pages are fully scaffolded (data/domain/presentation) but have **no `GoRoute` entries** in `app_router.dart` — unreachable in the running app |
| **Parent Gate (P01)** | "Hold to unlock" / Parent PIN screen specified in `hifzu-mobile-ux.md` (§P01) — no implementation found |
| **Notification settings + scheduling** | Reminder time/frequency UI and local/push notification delivery — not implemented |
| **Environment/build flavors** | `AppConfig.current` hardcodes `AppEnvironment.development`; `apiBaseUrl` defaults to `http://localhost:8000/api/v1` — no staging/prod flavor setup |
| **Token refresh / 401 handling** | `AuthInterceptor` attaches the token but there's no re-auth flow on 401 (currently masked because Sanctum tokens never expire) |
| **Offline/download audio + sync indicators** | UX spec requires "Continue Offline", "Download Audio", "Retry Sync" states and "never award duplicate XP on retry sync" — no offline/local-cache layer found |
| **Mobile test suite** | `find mobile/test -type f` returns nothing — zero widget/unit tests |
| **Analytics events** | `hifzu-mobile-ux.md` § Core Analytics Events lists a defined event taxonomy (`onboarding_completed`, etc.) — no analytics SDK/integration found |
| **Crash reporting** | No Sentry/Crashlytics wired into Dio's `ErrorInterceptor` or app bootstrap |

---

## 7. Ranked Backlog with Effort Estimates

Effort assumes one developer continuing the existing patterns (Action classes, Policy, Resource, Repository per module on the backend; existing Riverpod/go_router scaffolding on mobile). Days are working-days, not elapsed.

### 🔴 Critical (blocks a usable end-to-end MVP loop)

| # | Item | Est. (days) | Why critical |
|---|---|---:|---|
| 1 | Register Bank Hafazan, Murajaah, Dashboard, Subscription, AI providers in `ModulesServiceProvider` | 0.25 | Currently their route files never load, even once written |
| 2 | Remove/define the dangling `throttle:ai` rate limiter | 0.25 | Latent 500 error the moment any route is added to that group |
| 3 | Seed the full Quran (114 surahs / 6,236 ayahs) | 2–3 | Only 3 surahs / 15 ayahs exist; blocks Hafazan/Mission/Murajaah beyond the demo |
| 4 | Bank Hafazan backend: model, repository, list/get/update/summary endpoints | 3–4 | Core data backbone for Murajaah and Mastery |
| 5 | Gamification engine: `XpLog`/`Badge`/`MasteryScore` models + write-path triggered on Hafazan/Murajaah completion, update `children.total_xp`/streaks | 4–5 | "Immediate consequence" is a core UX principle; XP/streak fields are already exposed but always read 0 |
| 6 | Murajaah backend: due list, session CRUD, complete + spaced-repetition scheduling (`ease_factor`, `next_revision_at`) | 5–6 | Second half of the core learning loop ("Hafazan → Bank → Murajaah") |
| 7 | Mission `complete`/`cancel` + single `GET` | 1 | Mission lifecycle is incomplete without these |
| 8 | Dashboard backend: overview/progress/activity aggregation endpoints | 3–4 | Parent-facing payoff for everything above |
| 9 | Wire mobile routes for Bank Hafazan, Murajaah, Dashboard pages into `app_router.dart` | 1–2 | Existing UI is otherwise dead code |
| 10 | Migrate dev DB off SQLite to Postgres/MySQL + backup strategy | 2–3 | SQLite unsafe for concurrent production traffic |
| 11 | Sanctum token expiration policy + auth rate limiting (login/register) | 1 | No brute-force protection; tokens never expire |

**Critical subtotal: ~24–29 days**

### 🟡 Important (needed for a credible v1 / monetization / trust)

| # | Item | Est. (days) | Why important |
|---|---|---:|---|
| 12 | Subscription/Premium backend: plans catalog, checkout (Stripe + Billplz + ToyibPay), cancel/resume/portal, signed webhooks | 8–10 | Revenue path; 3 payment providers add integration overhead |
| 13 | Wire Premium page into mobile router + gate premium features | 1–2 | Without this, the subscription backend has no client |
| 14 | Auth completeness: password reset, email verification, logout-all-devices | 2–3 | Documented in contract; standard account-recovery expectations |
| 15 | Hafazan session `PATCH`/`DELETE` (edit/cancel unfinished session) | 1 | Documented in contract; needed for "retry sync" / correction flows |
| 16 | Mobile token-refresh / 401 → re-auth flow | 1 | Currently masked by non-expiring tokens; needed once #11 ships |
| 17 | Production env hardening: `APP_ENV=production`, `APP_DEBUG=false`, structured logging + error monitoring (Sentry/Bugsnag) | 1 | Currently dev config; no error visibility in prod |
| 18 | CI pipeline (run `php artisan test` + Pint + mobile `flutter test` on push) | 1–2 | No automation currently catches regressions before deploy |
| 19 | Subscription plans catalog (table or config seed) | 0.5 | Needed to back `GET /subscription/plans` |
| 20 | Parent Gate (PIN / hold-to-unlock) screen | 1–2 | Privacy/safety requirement in UX spec for shared-device model |
| 21 | Notification preferences (table + settings UI + scheduling) | 3–4 | Core retention mechanic per UX spec |

**Important subtotal: ~19.5–24.5 days**

### 🟢 Nice to Have (polish, scale, future scope)

| # | Item | Est. (days) | Notes |
|---|---|---:|---|
| 22 | Offline audio download + sync-state indicators | 3–5 | Significant feature; needed for "Continue Offline" UX states |
| 23 | Mobile test suite (widget + unit baseline) | 2–3 | Zero coverage today |
| 24 | Analytics SDK + event taxonomy from `hifzu-mobile-ux.md` | 1–2 | Product-metrics enabler, not launch-blocking |
| 25 | Crash reporting (Sentry/Crashlytics) on mobile | 1 | Improves triage post-launch |
| 26 | Mobile build flavors (dev/staging/prod `API_BASE_URL`) | 1 | Convenience/safety for release process |
| 27 | Certificate pinning | 0.5–1 | Defense-in-depth, not MVP-blocking |
| 28 | AI module (recitation assessment, etc.) | Unscoped | No spec in `openapi.yaml`/UX docs — needs product definition before estimation |

**Nice-to-have subtotal (excl. AI): ~8.5–13 days**

---

## Summary

| Priority | Item count | Est. range (days) |
|---|---:|---:|
| 🔴 Critical | 11 | 24–29 |
| 🟡 Important | 10 | 19.5–24.5 |
| 🟢 Nice to Have | 6 (+1 unscoped) | 8.5–13 |
| **Total (excl. AI)** | | **~52–66.5 days** (≈ 11–14 weeks for one developer) |

This aligns with the 5-phase roadmap from the MVP audit: Critical items map to Phases 0–1 (stabilize + close the core loop), Important items map to Phases 2–3 (parent value + monetization) plus production hardening, and Nice-to-Have items map to Phase 4+ polish.
