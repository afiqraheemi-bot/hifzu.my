# Student Account Architecture Lock

Date locked: 2026-06-15
Status: **LOCKED — describes the student account architecture as currently implemented.** This document records what exists in code today. It is not a design proposal. Any behavioral change to account types, ownership, or authorization requires a written rationale and explicit approval per §10.

---

## 1. Account Types

`children.account_type` (string(20), default `'junior'`, indexed) supports three values:

| Type | How it's produced | Notes |
|---|---|---|
| **Junior** | Default value for any child created via the normal parent flow (`ChildRepository::createForParent` never sets `account_type` explicitly — relies on the DB default). | The child has no login of their own; managed entirely by the parent (`user_id`). This is the original/pre-existing model. |
| **Teen** | `account_type = 'teen'`, set either at `POST /auth/register-student` (self-registration) or via `POST /api/v1/children/{child}/convert-to-student` (parent converts an existing Junior child). | Self-login account, linked via `account_user_id`. |
| **Adult** | `account_type = 'adult'`, same two creation paths as Teen. | Self-managed account, linked via `account_user_id`. |

**Validation:** `RegisterStudentRequest` and `ConvertChildToStudentRequest` both restrict `account_type` to `Rule::in(['teen', 'adult'])` — `junior` can never be set explicitly by either endpoint; it only ever arises as the unset default on parent-created children.

**User roles** (`users.role`): only `parent` (default, set by `createParent`) and `student` (set by `createStudent`). There is **no** `junior`/`teen`/`adult` value on `users.role` — those labels live exclusively on `children.account_type`. A single `student` role covers both Teen and Adult; no behavioral branch in policies, repositories, or actions currently distinguishes Teen from Adult — `account_type` is stored and exposed (via `ChildResource`) but not used to gate any logic.

---

## 2. Ownership Model

### Schema (`children` table)

- `user_id` — `uuid`, **nullable** (changed from NOT NULL by `2026_06_16_000001_add_student_account_fields_to_children_table.php`), FK → `users`, `restrictOnDelete()`. The original parent owner. `null` for a child created directly via `register-student` (Teen/Adult self-registration with no parent).
- `account_user_id` — `uuid`, nullable, FK → `users`, `nullOnDelete()`. The self-managed account's user, if one exists. `null` for Junior children.
- `account_type` — `string(20)`, default `'junior'`, indexed.

### Possible states of a `children` row

| `user_id` | `account_user_id` | `account_type` | Meaning |
|---|---|---|---|
| parent's id | `null` | `junior` | Standard parent-managed child (original model, unchanged). |
| `null` | student's id | `teen`/`adult` | Self-registered student with no parent account at all (`POST /auth/register-student`). |
| parent's id | student's id | `teen`/`adult` | Converted child — **dual ownership**: both the original parent and the new student account satisfy ownership (`POST /api/v1/children/{child}/convert-to-student`). |

### Ownership check

`app/Modules/Child/Domain/Policies/Concerns/ChecksChildOwnership.php`:

```php
protected function userOwnsChild(User $user, Child $child): bool
{
    return $child->user_id === $user->id || $child->account_user_id === $user->id;
}

protected function isActiveAccountHolder(User $user): bool
{
    return in_array($user->role, ['parent', 'student'], true) && $user->status === 'active';
}
```

A user "owns" a child if **either** `user_id` **or** `account_user_id` matches their id. Both conditions are checked with simple equality/`orWhere` — there is no precedence, priority, or "primary owner" concept between the two; a converted child's parent and student account have equal, independent access.

### Relations

- `Child::parent(): BelongsTo(User::class, 'user_id')`
- `Child::accountUser(): BelongsTo(User::class, 'account_user_id')`
- `User::children(): HasMany(Child::class, 'user_id')` — children this user parents.
- `User::learnerProfile(): HasOne(Child::class, 'account_user_id')` — this user's own self-managed learner profile, if any.

---

## 3. Parent Access Rules

- A user with `role = 'parent'` and `status = 'active'` passes `isActiveAccountHolder` and can:
  - `viewAny`/`create` children (`ChildPolicy::viewAny`/`create`).
  - `view`/`update`/`delete` any `Child` where `userOwnsChild` is true — i.e. where `child.user_id === parent.id` (the normal case) or, in the unusual case where a parent is *also* someone else's `account_user_id`, that row too.
- `ChildRepository::forParent` / `findForParent` (`EloquentChildRepository.php`) query `where('user_id', $parentId)->orWhere('account_user_id', $parentId)` — so `GET /api/v1/children` and `GET /api/v1/children/{id}` return rows matching either FK.
- Mission, Hafazan session, and Murajaah session policies grant access to a parent for any child/session where `child.user_id === parent.id` (via the `orWhere('account_user_id', ...)` form of the same query, which is a no-op for a normal parent since their id won't be in `account_user_id`).
- A parent who has converted a child to Teen/Adult (§6) **retains full access** to that child — conversion does not revoke or transfer parent access; it only adds a second owner.

---

## 4. Teen Access Rules

- A Teen is a `User` with `role = 'student'`, `status = 'active'`, linked via `children.account_user_id = user.id`.
- Login: `POST /auth/login` — `LoginParent::execute` allows `role in ['parent', 'student']` with `status === 'active'` (no Teen-specific branch).
- Access: identical mechanism to Adult and to Parent — `isActiveAccountHolder` + `userOwnsChild`. A Teen can view/manage only the `Child` row(s) where `account_user_id === teen.id` (and, if `user_id` happens to also equal their id — not a normal flow, also that row).
- **No age-based restriction, parental-consent gate, or reduced permission set exists for Teen vs Adult.** `account_type = 'teen'` is informational metadata only (exposed via `ChildResource.account_type`), not an authorization input.
- **No guardian concept exists** (§7) — a Teen can register via `POST /auth/register-student` with `account_type=teen` and **no link to any parent/guardian account at all** (`user_id = null` in that case). The only way a Teen account ends up linked to a parent is via the conversion flow (§6), which is parent-initiated, not Teen-initiated.

---

## 5. Adult Access Rules

- Mechanically identical to Teen (§4) — a `User` with `role = 'student'`, linked via `account_user_id`, `account_type = 'adult'`.
- No behavioral difference from Teen anywhere in policies, repositories, or actions. `account_type = 'adult'` vs `'teen'` is purely a stored/exposed label.
- An Adult self-registered via `POST /auth/register-student` (`account_type=adult`) has `user_id = null` — fully self-contained, no parent involved.

---

## 6. Parent → Student Conversion Policy

Endpoint: `POST /api/v1/children/{child}/convert-to-student` (`ChildController::convertToStudent`, `ConvertChildToStudent` action).

**Preconditions:**
- Caller must be authorized via `Gate::authorize('update', $child)` — i.e. must already own the child (`userOwnsChild`), which for a Junior child means `child.user_id === caller.id` (the parent).
- The child must not already be converted: if `child.account_user_id !== null`, the action throws a `ValidationException` (`child` → "This child profile already has its own account.") — **conversion is one-way and idempotent-rejecting**, not re-runnable.

**Effect (in `DB::transaction`):**
1. A new `User` is created via `UserRepository::createStudent` (`role = 'student'`, `status = 'active'`) from the request's `email`/`password`/`phone`, with `name` defaulting to the child's existing `name` if not supplied.
2. The **existing** `Child` row is updated: `account_user_id = new_user.id`, `account_type = request.account_type` (`teen`/`adult`), `updated_by = parent.id`.
3. `user_id` is **left unchanged** — the parent remains the original owner.
4. Returns an `AuthResult` (new user + Sanctum token) so the Teen/Adult can log in immediately.

**Result:** the child row becomes dual-owned (§2 row 3). Both the parent and the new student account can independently authenticate and access the same `Child`, its missions, Hafazan sessions, and Murajaah sessions.

**Not implemented (no equivalent exists):**
- No reverse conversion (student → junior / unlinking a converted account).
- No re-conversion or re-assignment to a different student account once converted.
- No parent notification/consent step beyond the parent being the one who calls the endpoint.

---

## 7. Guardian Linking Policy

**No guardian concept exists in this codebase.** Confirmed via repository-wide search — zero matches for "guardian" in any model, migration, policy, route, or controller. The word appears only in a test name (`test_a_teen_can_register_as_a_student_without_a_guardian`) documenting the *absence* of a requirement, not an implemented relationship.

Consequences:
- There is no `guardians` table, no `guardian_id`/`guardian_user_id` column, no guardian model, policy, or endpoint.
- A Teen who self-registers via `POST /auth/register-student` has **no link to any parent/guardian** — `user_id = null` permanently (unless a parent later... there is no mechanism for a parent to "claim" or link to an independently-registered student's `Child` row; the conversion flow in §6 only operates on a child the parent *already* owns).
- The only relationship between a parent and a Teen/Adult account is the dual-ownership produced by §6 conversion, which is **not** a guardian relationship (no permission asymmetry, no consent gating, no oversight-only mode) — it is full, equal, independent ownership for both parties.

---

## 8. Authorization Rules

All four child-scoped policies use the shared `ChecksChildOwnership` trait (`app/Modules/Child/Domain/Policies/Concerns/ChecksChildOwnership.php`, full content in §2).

| Policy | Method | Rule |
|---|---|---|
| `ChildPolicy` | `viewAny`, `create` | `isActiveAccountHolder($user)` |
| `ChildPolicy` | `view`, `update`, `delete` | `isActiveAccountHolder($user) && userOwnsChild($user, $child)` |
| `MissionPolicy` | `view` | `isActiveAccountHolder($user) && $mission->child()->where(fn($q) => $q->where('user_id', $user->id)->orWhere('account_user_id', $user->id))->exists()` |
| `MissionPolicy` | `start`, `update` | `view(...)` **and** `$mission->status` in `['pending', 'active']` |
| `HafazanSessionPolicy` | `create(User, Child)` | `isActiveAccountHolder($user) && userOwnsChild($user, $child)` |
| `HafazanSessionPolicy` | `view(User, HafazanSession)` | same `orWhere` pattern as `MissionPolicy::view`, applied to `$session->child()` |
| `HafazanSessionPolicy` | `complete` | `view(...)` **and** `$session->status === 'in_progress'` |
| `MurajaahSessionPolicy` | `create(User, Child)` | identical to `HafazanSessionPolicy::create` |
| `MurajaahSessionPolicy` | `view(User, MurajaahSession)` | identical to `HafazanSessionPolicy::view` |

`isActiveAccountHolder` admits both `role = 'parent'` and `role = 'student'` equally — **there is no role-based privilege difference between a parent and a student account** anywhere in these policies. The only thing that determines what a user can access is which `Child` row(s) their `user_id` or `account_user_id` appears on.

---

## 9. Acceptance Criteria

This architecture is considered **accurately documented and locked** as long as all of the following hold:

- [ ] `children.account_type` is a `string(20)` column, default `'junior'`, with values restricted by request validation to `teen`/`adult` for self-registration/conversion (junior is never set explicitly).
- [ ] `children.user_id` is nullable; `children.account_user_id` is nullable, FK → `users`, `nullOnDelete()`.
- [ ] `ChecksChildOwnership::userOwnsChild` and `::isActiveAccountHolder` remain the sole ownership/authorization primitives used by `ChildPolicy`, `MissionPolicy`, `HafazanSessionPolicy`, `MurajaahSessionPolicy`.
- [ ] `users.role` supports exactly `parent` and `student`; no other role value gates child access.
- [ ] `POST /auth/register-student` requires `account_type in [teen, adult]` and creates a `Child` with `user_id = null`, `account_user_id = new_user.id`.
- [ ] `POST /auth/login` accepts both `parent` and `student` roles with `status = active`.
- [ ] `POST /api/v1/children/{child}/convert-to-student` requires the caller to already own the child, rejects re-conversion (`account_user_id !== null`), and preserves `user_id` while setting `account_user_id`/`account_type`.
- [ ] No guardian table, column, model, or endpoint exists.
- [ ] `php artisan test` passes — `tests/Feature/StudentAuthApiTest.php` (6 tests), `tests/Feature/ConvertChildToStudentApiTest.php` (3 tests), and `tests/Feature/AuthApiTest.php` (6 tests) all green.

---

## 10. Change Policy

Any change to account types, the `account_user_id`/`account_type` columns, `ChecksChildOwnership`, the four child-scoped policies, `register-student`, `login`, or `convert-to-student` requires:

1. A written rationale (what gap or requirement the current model doesn't satisfy — e.g. introducing an actual guardian/consent model, age-gating Teen accounts, allowing reverse conversion).
2. An updated version of this document reflecting the new state, with the specific sections (§1–§9) that changed clearly marked.
3. Explicit approval before merge.

This document is descriptive of an already-implemented system — it does not itself authorize new work, and absence of a feature here (e.g. "no guardian concept") is not, by itself, a backlog item; it is the current, intentional state pending a future decision.
