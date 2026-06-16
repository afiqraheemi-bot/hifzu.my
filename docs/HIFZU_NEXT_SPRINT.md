# Hifzu — Next Sprint Plan (Parent & Child MVP)

**Scope rule applied throughout this document:** only work that is required
for a parent and their child to use Hifzu end-to-end (sign up → create
profile → pick a mission → memorize → revise → see progress → optionally
subscribe). **Teacher-facing features are explicitly excluded** — `users.role
= teacher` exists in the schema, but no module, endpoint, or UX screen for it
exists anywhere in the repo, and none is added here.

---

## 1. Module Scorecard

Scored for the **parent/child MVP only**. "Business Value" = how essential
the module is to the parent/child loop described in `mobile-ux.md` /
`hifzu-mobile-ux.md` (Home, Hafazan, Bank, Murajaah, Dashboard, Premium).
"Implementation" = % of that module's spec'd surface that exists and is
tested today (from `docs/IMPLEMENTATION_STATUS.md`). "Gap" = `100 -
Implementation`. "MVP Priority" = `Business Value × Gap / 100` — higher means
more value is currently blocked.

| Module | Business Value | Implementation | Gap | MVP Priority |
|---|---|---|---|---|
| Authentication | 100 | 50% | 50 | **50** |
| Child Management | 100 | 100% | 0 | 0 — done |
| Mission System | 75 | 50% | 50 | **37.5** |
| Hafazan | 100 | 85% | 15 | 15 |
| Murajaah | 95 | 100% | 0 | 0 — done |
| Bank Hafazan | 85 | 50% | 50 | **42.5** |
| Gamification (XP/Streak/Badges) | 80 | 40% | 60 | **48** |
| Dashboard (Parent) | 90 | 60% | 40 | **36** |
| Subscription / Premium | 70 | 0% | 100 | **70** |
| AI Assessment | 20 | 0% | 100 | 20 |

*Teacher Dashboard: not scored — out of scope, unspecified in `openapi.yaml`/`SCHEMA.md`.*

### Reading the table

- **Subscription scores highest by raw priority (70)** — but its gap is 100%
  across **three payment gateways** (Stripe, Billplz, ToyibPay) plus
  webhooks. That's disproportionate effort relative to a single sprint and
  isn't required for a child to *use* the product. See [§3](#3-subscription-strategy-decision-needed)
  for the recommended scope cut.
- **Bank Hafazan (42.5) and Gamification (48)** are high-leverage: the
  underlying domain logic already exists (`SpacedRepetitionEngine`,
  `memorization_bank`, `total_xp`/streak columns) — what's missing is mostly
  read endpoints and a badges catalog, not new domain design.
- **Authentication (50)** is high-priority not because it's central to the
  learning loop, but because its gap (`forgot-password`/`reset-password`) is
  a hard launch blocker — a locked-out parent has no recovery path at all.
- **Mission System (37.5)** and **Dashboard (36)** close out the core loop:
  without `mission complete/cancel`, missions never end; without
  `dashboard/progress` + `dashboard/activity`, the Dashboard tab is
  incomplete per `mobile-ux.md` §10.
- **Hafazan (15)** and **Murajaah/Child (0)** are in good shape — small or no
  remaining work.
- **AI Assessment (20)**: low business value *for this MVP* because it isn't
  referenced in the parent/child UX flows at all — excluded from this sprint.

---

## 2. Prioritized Sprint Backlog

Ordered by MVP Priority, adjusted for effort and dependency order. Each item
references the existing code it builds on.

### P0 — Core loop blockers

1. **Auth: password recovery** (`forgot-password`, `reset-password`)
   - Add `Application/Actions/RequestPasswordReset`,
     `Application/Actions/ResetPassword`, routes in
     `app/Modules/Auth/routes/api.php`, mailable for the reset link.
   - Uses Laravel's built-in `PasswordBroker` / `password_reset_tokens`
     table conventions — minimal new infrastructure.
   - **Why first**: a parent locked out of their account is a hard stop, and
     this is small relative to its blocker severity.

2. **Mission: complete & cancel** (`POST /missions/{missionId}/complete`,
   `POST /missions/{missionId}/cancel`)
   - New actions `CompleteMission`, `CancelMission` in
     `app/Modules/Mission/Application/Actions/`, following the
     `StartMission`/`MissionPolicy` pattern already in place.
   - **Why now**: without these, a mission can never reach a terminal state
     except by being superseded — the dashboard's `mission_progress` and the
     "pick next mission" flow both depend on missions actually completing.

3. **Bank Hafazan: read API** (`GET /children/{childId}/bank-hafazan`,
   `GET /bank-hafazan/{bankItemId}`, `PATCH /bank-hafazan/{bankItemId}`,
   `GET /children/{childId}/bank-hafazan/summary`)
   - Almost pure plumbing: `MemorizationBankRepository`,
     `SpacedRepetitionEngine`, and `MemorizationBankResource` already exist
     (built for the Murajaah Engine). Add
     `ListMemorizationBank`/`GetMemorizationBankItem`/`UpdateMemorizationBankItem`/`SummarizeMemorizationBank`
     actions, a controller, a policy, and fill in
     `app/Modules/BankHafazan/routes/api.php`.
   - **Why now**: this is the entire backend for the "Bank Hafazan" tab
     (`mobile-ux.md` §8) — currently the only window into per-ayah retention
     is the dashboard's aggregate counts.

4. **Dashboard: `/progress` and `/activity`**
   - `GET /children/{childId}/dashboard/progress` (XP/streak/mastery over
     7/30/90/365-day windows) and `GET /children/{childId}/dashboard/activity`
     (timeline of completed Hafazan/Murajaah sessions with XP earned).
   - Both can be built on `hafazan_sessions` + `murajaah_sessions`
     (`completed_at`, `xp_earned`) — no new tables needed for a v1.
   - **Why now**: completes the Dashboard tab (`mobile-ux.md` §10:
     "Progress", "Activity", "Badges" are the three sub-sections; this item
     covers the first two).

### P1 — Engagement & retention completeness

5. **Gamification v1: badges**
   - Model + migration-backed catalog for `badges` (table already exists),
     a small rules engine (e.g. "first session", "7-day streak", "surah
     completed") evaluated inside `RecordChildProgress` or as a follow-up
     listener, and `GET /children/{childId}/dashboard/badges` (or fold into
     `/dashboard/activity`).
   - **Why P1 not P0**: XP and streaks (the higher-value half of
     gamification) already work end-to-end; badges are the remaining
     "Badges" section of the Dashboard tab and a motivational add-on, not a
     functional blocker.
   - `xp_logs`/`mastery_scores` are **not** included here — defer until
     badges are live and there's real session data to score against.

6. **Hafazan: session abandon/update** (`PATCH`/`DELETE
   /hafazan/sessions/{sessionId}`)
   - Mirrors the `MurajaahSessionController::update`/`destroy` +
     `isModifiable()` pattern already shipped for Murajaah.
   - **Why P1**: a child who starts a Hafazan session and walks away leaves
     it stuck `in_progress` forever. Not launch-blocking (a new session can
     still be started), but a known rough edge.

### P2 — Monetization & hardening

7. **Subscription: minimal single-provider paywall** — see [§3](#3-subscription-strategy-decision-needed).

8. **Auth hardening**: `logout-all` (revoke all tokens) and
   `email/verification-notification`.
   - Both are security/trust improvements rather than functional blockers
     for a closed or invite-based beta; bundle into the same sprint as
     Subscription since both touch `AuthController`/`routes/api.php`.

---

## 3. Subscription Strategy (decision needed)

`openapi.yaml` specifies 7 Subscription endpoints across **three** payment
providers (Stripe, Billplz, ToyibPay). Implementing all three before any
parent has used the core product is high effort for unproven demand.

**Recommendation**: scope this sprint's Subscription work to:
- `GET /subscription/plans` (static plan list, no gateway needed)
- `GET /subscription` (current status — defaults to a free plan for every
  child until a subscription exists)
- `POST /subscription/checkout`, `POST /subscription/cancel`,
  `POST /subscription/webhooks/stripe` — **Stripe only**

Defer Billplz/ToyibPay and `/subscription/resume`/`/portal` to a follow-up
sprint once the Stripe path is validated. This keeps Premium gating
functional (so `mobile-ux.md`'s Premium screens and feature gates have a real
backend) without committing to all three gateways up front.

If the launch is intended as a **free beta** (no paywall at all), Subscription
can be deferred entirely past this sprint — every other item in this plan is
independent of it.

---

## 4. Explicitly Out of Scope for This Sprint

- **Teacher Dashboard** — per instruction; no module, contract, or UX exists.
- **AI Assessment** — unspecified in `openapi.yaml`; empty unregistered
  stub with a dangling `throttle:ai` rate limiter (see
  `docs/IMPLEMENTATION_STATUS.md` Technical Debt).
- **Billplz / ToyibPay gateways, `/subscription/resume`, `/subscription/portal`**
  — deferred per §3.
- **`xp_logs` audit trail and `mastery_scores`** — deferred until badges
  (item 5) are live and generating real engagement data to score.
- **Mission `GET/PATCH/DELETE /missions/{missionId}`** (direct fetch/edit) —
  the list + active + start + complete/cancel flow covers the full
  parent/child mission lifecycle; direct single-mission CRUD has no UX
  driver in `mobile-ux.md` and can wait.
