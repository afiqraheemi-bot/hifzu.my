# Student Account Architecture Proposal

**Goal:** support three user modes without large-scale refactoring or
high-risk migrations:

1. **Junior Student** — parent required (child has no login of their own)
2. **Teen Student** — parent optional (teen has their own login; a guardian
   link is optional)
3. **Adult Student** — self-managed (the account holder *is* the learner)

No code was changed as part of this proposal.

---

## 1. Current State

### 1.1 `users` table
`database/migrations/2026_06_14_000001_create_users_table.php`

| Column | Notes |
|---|---|
| `id` | UUID PK |
| `name`, `email` (unique), `email_verified_at`, `password`, `phone` | standard auth fields |
| `role` | string(30), default `'parent'` — no enum, free-text |
| `status` | string(30), default `'active'` |
| audit/soft-delete | `created_by`/`updated_by`/`deleted_by`, timestamps |

`role` is documented (`SCHEMA.md`) as covering "Parent, teacher, and
administrator accounts" — there is **no `'student'` role today**, and no
account type represents "a person who is themselves the learner."

### 1.2 `children` table
`database/migrations/2026_06_14_000002_create_children_table.php`

| Column | Notes |
|---|---|
| `id` | UUID PK |
| `user_id` | **FK → users, `restrictOnDelete()`, NOT NULL** — the owning account |
| `name`, `date_of_birth`, `gender`, `avatar_url`, `learning_level` | profile fields |
| `total_xp`, `current_streak`, `longest_streak`, `last_activity_date` | gamification (cross-ref `docs/MURAJAAH_ENGINE.md`) |
| audit/soft-delete | standard |

`Child::parent(): BelongsTo(User::class, 'user_id')` — a `children` row is a
**learner profile**, always owned by exactly one `users` row, and the
learner profile itself **cannot authenticate** (it has no email/password —
those live only on `users`).

Every domain table that matters (`missions`, `hafazan_sessions`,
`murajaah_sessions`, `memorization_bank`, `mastery_scores`, `xp_logs`,
`badges`) is keyed off `children.id`, **not** `users.id` — this is the most
important fact for this proposal: the learning-domain schema doesn't need to
change at all, only the `users`↔`children` relationship.

### 1.3 Authentication flow
- `POST /auth/register` → `RegisterParentRequest` → `RegisterParent` action
  → `EloquentUserRepository::createParent()`, which **hardcodes**
  `'role' => 'parent', 'status' => 'active'`.
- `POST /auth/login`, `GET /auth/me`, `POST /auth/logout` — standard Sanctum
  bearer-token flow.
- There is **no self-registration path for a learner**. The only way a
  `children` row is created is via `POST /children` by an authenticated
  `role=parent` user (`ChildPolicy::create`).

### 1.4 Authorization flow
Every child-scoped policy repeats the same shape
(`ChildPolicy`, `MissionPolicy`, `HafazanSessionPolicy`, `MurajaahSessionPolicy`):

```php
$user->role === 'parent'
    && $user->status === 'active'
    && $child->user_id === $user->id   // or via $child->relation()
```

Two hardcoded assumptions are baked into **every** policy:
1. Only `role === 'parent'` accounts can act on a child.
2. Ownership is a single equality check against `children.user_id`.

---

## 2. What changes for each mode

| Mode | Has own login? | Guardian required? | What's missing today |
|---|---|---|---|
| Junior | No | Yes | **Nothing** — this is the current model exactly. |
| Teen | Yes | No (optional) | A `users` row whose `role` isn't `'parent'`, that is *itself* the learner — and a way for `children.user_id` to be absent or to point at a guardian added later. |
| Adult | Yes (= the learner) | No | Same as Teen, minus the optional guardian link. |

The unifying gap: **`children.user_id` currently means "the one account that
owns and authenticates for this profile."** For Teen/Adult, the *learner's
own account* needs to fill that role instead of (or in addition to) a
guardian's.

---

## 3. MVP Architecture (minimal, additive, low migration risk)

### 3.1 Schema changes to `children` (the only table that changes)

| Change | Type | Risk |
|---|---|---|
| `user_id` → **nullable** | `ALTER COLUMN ... DROP NOT NULL` | Very low — no existing row has `user_id = NULL`, so no backfill; widening a constraint is non-breaking on Postgres and SQLite alike. |
| Add `account_user_id` | nullable UUID, FK → `users`, `nullOnDelete()`, indexed | Additive — new nullable column, default `NULL` for all existing rows. |
| Add `account_type` | string(20), default `'junior'`, indexed | Additive — every existing row gets `'junior'` by default, which is correct for 100% of current data. |

**Semantics after the change:**

| Column | Meaning |
|---|---|
| `user_id` | The **guardian/managing account**, if any. Nullable. |
| `account_user_id` | The **learner's own login account**, if any. Nullable. |
| `account_type` | `junior` \| `teen` \| `adult` — drives UI/authorization nuance (e.g. whether to show parental-gate screens). |

**Invariant** (app-level, not a DB constraint — see §3.4): at least one of
`user_id` / `account_user_id` must be non-null.

| Mode | `user_id` | `account_user_id` | `account_type` |
|---|---|---|---|
| Junior | parent's `users.id` | `NULL` | `junior` |
| Teen (no guardian yet) | `NULL` | teen's own `users.id` | `teen` |
| Teen (guardian linked) | parent's `users.id` | teen's own `users.id` | `teen` |
| Adult | `NULL` | adult's own `users.id` | `adult` |

This requires **zero changes** to `missions`, `hafazan_sessions`,
`murajaah_sessions`, `memorization_bank`, or any other table — they all key
off `children.id`, which is unaffected.

### 3.2 `users.role` — add `'student'`

No schema change (it's already a free-text `string(30)`). `'student'`
becomes a valid value alongside `'parent'`/`'teacher'`/`'admin'`. A
`'student'` account is one whose `users.id` appears in some `children.account_user_id`.

### 3.3 Authentication changes

- **Existing `POST /auth/register` is unchanged** — continues to create
  `role=parent` accounts for the Junior flow (parent registers, then
  `POST /children` as today, landing with `account_type='junior'` by
  default).
- **New `POST /auth/register-student`** — a parallel registration action
  (`RegisterStudent`, mirroring `RegisterParent`) that, in one transaction:
  1. Creates a `users` row with `role='student'`.
  2. Creates a `children` row with `account_user_id = <new user id>`,
     `user_id = NULL`, and `account_type` derived from the request
     (`teen` or `adult` — e.g. based on a `date_of_birth`/`account_type`
     field in the request).
  - Kept as a **separate endpoint** rather than overloading
    `RegisterParentRequest`'s validation rules — smaller diff, no risk of
    regressing the existing Junior registration flow.
- **`GET /auth/me`** — for a `role=student` user, `UserResource` additionally
  exposes the linked `children` profile (its `id`), so the mobile app can go
  straight to the learner experience without a "select child" step. This is
  additive to the resource, not a breaking change.

### 3.4 Authorization changes

Extract one shared helper, used by every child-scoped policy:

```php
// e.g. App\Modules\Child\Domain\Policies\Concerns\OwnsChild (illustrative — no code written)
function userOwnsChild(User $user, Child $child): bool
{
    return $child->user_id === $user->id
        || $child->account_user_id === $user->id;
}
```

Every policy's check becomes:

```php
in_array($user->role, ['parent', 'student'], true)
    && $user->status === 'active'
    && userOwnsChild($user, $child)
```

This is a **mechanical, low-risk change** to 4 existing policy files (plus
the new Bank Hafazan / Dashboard policies from `docs/HIFZU_NEXT_SPRINT.md`,
which should be written against this shared helper from day one rather than
copying the old pattern).

The "at least one of `user_id`/`account_user_id` is set" invariant from §3.1
is enforced here too: `userOwnsChild()` naturally returns `false` for both if
both are `NULL`, so a malformed row is simply inaccessible rather than a
security hole — but it should still be enforced at write time (model
`creating`/`saving` event, or a database `CHECK` constraint on Postgres) so
such a row can never be created.

### 3.5 What does NOT change

- `Child` model's relationship to `missions`/`hafazan_sessions`/etc. — unchanged.
- `RecordChildProgress`, `SpacedRepetitionEngine`, `ReviewMemorizationBankEntry` — unchanged (all operate on `children.id`).
- Existing Junior parent/child flows, including all 25 passing tests —
  unaffected, since every existing row has `user_id` set and
  `account_user_id = NULL`/`account_type = 'junior'` by default.

---

## 4. Future Architecture (post-MVP, not required now)

### 4.1 Guardian linking after the fact (Teen "parent optional → parent linked later")
A Teen registers via `POST /auth/register-student` with `user_id = NULL`.
Later, a parent can be linked via an invite flow:

- `POST /children/{childId}/guardian-invitations` (by the teen) → generates a
  token.
- `POST /guardian-invitations/{token}/accept` (by the parent, authenticated
  as `role=parent`) → sets `children.user_id = <parent's id>`.

No schema change beyond §3.1 is needed — this just populates a column that
was already nullable. The invitation token itself could live in a small new
table (`child_guardian_invitations`) or as a signed URL with no storage at
all (Laravel's signed-route mechanism) — deferred until this flow is
prioritized.

### 4.2 Multiple guardians per child
Not required by any current product spec (`mobile-ux.md` describes a single
parent persona). If ever needed, this would require a pivot table
(`child_guardians: child_id, user_id, relationship`) rather than overloading
`children.user_id` — but this is explicitly **out of scope** until a real
requirement appears.

### 4.3 Teen → Adult transition (age of majority)
`account_type` can be updated in place (`teen` → `adult`) by a scheduled
check against `children.date_of_birth`, or manually. If a guardian link
(`user_id`) exists at that point, product decides whether it becomes
read-only/view-access or is cleared — this is a policy/business decision, not
a schema change.

### 4.4 Type-safe roles
Once `'student'` is introduced, this is the natural point to convert
`users.role` / `users.status` / `children.account_type` to native PHP enums
with Laravel casts — cross-referenced in
`docs/ARCHITECTURE_RISK_ASSESSMENT.md` §1.9/§4.7. Not required for the MVP
change in §3, but touches the same files, so worth bundling into the same PR.

---

## 5. Required Database Changes (summary)

One additive migration on `children`:

```text
ALTER TABLE children ALTER COLUMN user_id DROP NOT NULL;
ALTER TABLE children ADD COLUMN account_user_id UUID NULL
    REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE children ADD COLUMN account_type VARCHAR(20) NOT NULL DEFAULT 'junior';
CREATE INDEX children_account_user_id_idx ON children (account_user_id);
CREATE INDEX children_account_type_idx ON children (account_type);
```

No other table changes. No backfill required (defaults are correct for all
existing rows).

---

## 6. Required API Changes (summary)

| Change | Type |
|---|---|
| `POST /auth/register-student` (new) | New endpoint + `RegisterStudentRequest` + `RegisterStudent` action — mirrors `RegisterParent`, also creates the `children` profile row. |
| `GET /auth/me` — `UserResource` | Additive field: linked `children` profile id/summary when `role=student`. |
| `ChildPolicy`, `MissionPolicy`, `HafazanSessionPolicy`, `MurajaahSessionPolicy` | Internal authorization-logic change only (shared `userOwnsChild()` helper, allow `role IN ('parent','student')`) — **no route signature changes**. |
| New Bank Hafazan / Dashboard policies (Sprint 2, `docs/HIFZU_NEXT_SPRINT.md`) | Should be written against `userOwnsChild()` from the start, not the old per-policy pattern. |
| `POST /auth/register` (existing) | **Unchanged.** |
| `POST /children` (existing) | **Unchanged** — continues to set `user_id = auth()->id()`, `account_user_id = NULL`, `account_type` defaults to `'junior'`. |
| Guardian invitation endpoints (§4.1) | **Deferred** — future work, not required for MVP. |

---

## 7. Parent-Child Linking Model

- **Cardinality (MVP):** each `children` row has **0 or 1** guardian
  (`user_id`) and **0 or 1** self-login account (`account_user_id`), with the
  invariant that at least one is set.
- **Junior:** guardian only. Created via the existing parent-driven
  `POST /children` flow — unchanged.
- **Teen:** self-login required, guardian optional — created via
  `POST /auth/register-student`; guardian link added later via §4.1's
  invitation flow (deferred).
- **Adult:** self-login only, no guardian — created via
  `POST /auth/register-student` with `account_type='adult'`.
- A guardian `users` row can still own **multiple** `children` rows (existing
  `User::children(): HasMany` — e.g. a parent with several Junior children),
  and independently, that same guardian could *also* have their own Adult
  `children` profile (`account_user_id = self`) — the two relationships are
  orthogonal and both already fall out of this model without extra schema.

---

## 8. Why this satisfies the stated constraints

- **"Keep existing `children` table if possible"** — yes; no new table is
  introduced, no existing column is removed or renamed.
- **"Avoid large-scale refactoring"** — the only code changes are: one new
  registration action/endpoint, one `UserResource` addition, and a
  mechanical extraction of the existing per-policy ownership check into a
  shared helper used by the same 4 (soon 6+) policy files.
- **"Minimize migration risk"** — every schema change is additive
  (`NULL`-able new columns, widening a `NOT NULL` constraint) with
  zero-row backfill; all 25 existing tests continue to pass unmodified
  because every existing `children` row satisfies the new model exactly as
  `account_type='junior'`, `account_user_id=NULL`.
