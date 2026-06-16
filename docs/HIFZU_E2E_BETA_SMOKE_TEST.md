# HIFZU E2E Beta Smoke Test

Date: 2026-06-15
Status: **Run completed.** Defines and verifies the full beta user journey using existing APIs and UI only. No architecture changes, no new features. One missing regression test (a full end-to-end journey test through the public API) was added per the task's "add missing regression tests only if a gap is found" instruction — see §3.

---

## 1. Scope & Constraints

- Do not change architecture (see [QURAN_DATASET_LOCK.md](QURAN_DATASET_LOCK.md), [STUDENT_ARCHITECTURE_LOCK.md](STUDENT_ARCHITECTURE_LOCK.md), [MURAJAAH_ENGINE_LOCK.md](MURAJAAH_ENGINE_LOCK.md), [GAMIFICATION_LOCK.md](GAMIFICATION_LOCK.md)).
- Do not add new features.
- Use existing APIs and UI only.
- Add missing regression tests only if a genuine coverage gap is found.

---

## 2. The 14-Step Beta Journey — Coverage Map

| # | Step | API | Flutter UI | Existing test evidence |
|---|---|---|---|---|
| 1 | Parent registers and logs in | `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me`, `POST /api/v1/auth/logout` | `register_page.dart`, `login_page.dart` (`AuthController.register`/`.login`) | `tests/Feature/AuthApiTest.php` (register, login+me+logout, invalid credentials) |
| 2 | Parent creates/selects a child profile | `POST /api/v1/children`, `GET /api/v1/children`, `GET /api/v1/children/{id}` | `create_child_page.dart`, `child_page.dart` (`selectedChildProvider`) | `tests/Feature/ChildApiTest.php::test_parent_can_manage_their_child_profiles` |
| 3 | User opens Quran/Mission list | `GET /api/v1/surahs` (public), `GET /api/v1/children/{child}/missions` | `MissionPage` (renders `missionCatalog` + `missionsProvider`), `QuranBrowserPage` (`surahsProvider`) | `tests/Feature/HafazanApiTest.php::test_guest_can_list_surahs`; `mobile/test/features/hafazan/quran_browser_page_test.dart` |
| 4 | User selects "Misi Pilihan Saya" | n/a (client-side catalog selection) | `mission_catalog.dart` (`key: 'pilihan-saya'`, `custom: true`, `surahNumber: null`) → `MissionDetailPage` | Catalog entry confirmed by inspection; no dedicated widget test for `MissionDetailPage` (see §4) |
| 5 | User selects one surah | n/a (client picks a surah for the custom mission, then `POST /api/v1/children/{child}/missions`) | `MissionDetailPage` — `DropdownButtonFormField` shown only `if (item.custom)`, bound to `surahsProvider`; `_start()` calls `missionSelectionControllerProvider.selectSurah(...)` | `tests/Feature/MissionApiTest.php::test_parent_can_select_and_read_the_active_mission`; `tests/Feature/HafazanApiTest.php::test_completed_custom_mission_ayahs_enter_the_due_murajaah_queue` (creates a custom mission via the same `surahs: [...]` payload) |
| 6 | User starts Hafazan session | `POST /api/v1/children/{child}/hafazan/sessions` | `HafazanPage` (`hafazanFlowControllerProvider`, started from `MissionDetailPage._start()`) | `tests/Feature/HafazanApiTest.php::test_parent_can_start_and_complete_a_hafazan_session` |
| 7 | User completes Hafazan | `POST /api/v1/hafazan/sessions/{session}/complete` | `HafazanPage` — per-ayah "I recalled it / Needs work" then "Complete Session" → `_ResultView` | `tests/Feature/HafazanApiTest.php::test_parent_can_start_and_complete_a_hafazan_session` |
| 8 | System creates `memorization_bank` entries | (side effect of #7, via `ReviewMemorizationBankEntry`) | n/a | Same test: `assertDatabaseCount('memorization_bank', 3)` and per-ayah field assertions |
| 9 | `next_revision_at` = +1 day for first completion | (side effect of #7) | n/a | `assertInitialRecallSchedule()` helper in `HafazanApiTest.php` — asserts `repetition_count=1`, `interval_days=1`, `next_revision_at == last_reviewed_at + 1 day` |
| 10 | Murajaah due queue is empty today | `GET /api/v1/children/{child}/murajaah/due` | `MurajaahPage` (`murajaahDueProvider`) | `HafazanApiTest::test_completed_custom_mission_ayahs_enter_the_due_murajaah_queue` (`assertJsonCount(0, 'data')` immediately after completion); `MurajaahApiTest::test_due_endpoint_returns_only_entries_due_for_revision` |
| 11 | Forcing `next_revision_at` to today shows the ayah in Murajaah | `GET /api/v1/children/{child}/murajaah/due` | `MurajaahPage` — renders due entries via `_DueAyahTile` (surah name, "Ayah N", ayah text) | `HafazanApiTest::test_completed_custom_mission_ayahs_enter_the_due_murajaah_queue` (`$this->travel(1)->day()` then `assertJsonCount(3, 'data')`); `mobile/test/features/murajaah/murajaah_page_test.dart` (renders a due entry) |
| 12 | Completing Murajaah updates `repetition_count`, `retention_score`, `interval_days`, `next_revision_at` | `POST /api/v1/children/{child}/murajaah/sessions` (schedule) + `POST /api/v1/murajaah/sessions/{session}/complete` | **No UI path exists** — see Bug B1 in §5 | `MurajaahApiTest::test_parent_can_complete_a_revision_session_and_recompute_schedule` (API-level, fully covered) |
| 13 | XP and streak update correctly | (side effect of #7 and #12, via `RecordChildProgress`) | `DashboardPage` / `ChildResource` expose `total_xp`, `current_streak`, `longest_streak` | `HafazanApiTest` and `MurajaahApiTest` both assert `total_xp`/`current_streak`/`longest_streak` after completion (see [GAMIFICATION_LOCK.md](GAMIFICATION_LOCK.md)) |
| 14 | Dashboard reflects latest progress | `GET /api/v1/children/{child}/dashboard` | `DashboardPage` | `tests/Feature/DashboardApiTest.php` (xp, streak, memorized_verses, murajaah.due_today, mission_progress) |

---

## 3. Gap Found & Regression Test Added

**Gap:** every step above had test coverage, but no single test exercised the **entire journey end-to-end through the real public API** (register → login → create child → select mission → hafazan → murajaah → dashboard) the way a beta user actually would. Each existing test builds its own isolated context via `Sanctum::actingAs()` and direct model factories, so a regression that only manifests when chaining steps together (e.g. token handling across requests, or state not surviving from one module to the next) would not be caught.

**Added:** `tests/Feature/BetaJourneySmokeTest.php::test_full_beta_journey_from_registration_to_dashboard` — a single chained test covering all 14 steps via `postJson`/`getJson` with a real bearer token from `/auth/register` + `/auth/login`, asserting:

- registration + login + `/auth/me` (step 1)
- child creation (step 2)
- public `/surahs` + empty mission list (step 3)
- custom mission creation for the seeded surah (steps 4-5)
- hafazan session start + complete, `xp_earned = 30` (steps 6-7)
- `memorization_bank` count = 3, initial schedule = `+1 day` (steps 8-9)
- due queue empty, then non-empty after `travel(1)->day()` (steps 10-11)
- murajaah session schedule + complete, `xp_earned = 15`, and per-ayah `repetition_count=2`, `interval_days=6`, `memorization_status='memorized'`, `retention_score=100`, `next_revision_at = last_reviewed_at + 6 days` (step 12)
- dashboard reflects `xp.total=45`, `streak.current=2`, `streak.longest=2`, `murajaah.due_today=0`, `memorized_verses.count=3` (steps 13-14)

This test does not change any architecture, formula, or endpoint — it only adds coverage, per [MURAJAAH_ENGINE_LOCK.md](MURAJAAH_ENGINE_LOCK.md) §12 and [GAMIFICATION_LOCK.md](GAMIFICATION_LOCK.md) §9 (which require these existing tests to keep passing).

---

## 4. Test Results

### Laravel (`php artisan test`)

```
Tests:    56 passed (303 assertions)
Duration: 1.34s
```

All 56 tests pass, including the new `BetaJourneySmokeTest` (36 assertions on its own).

### Flutter analyze (`mobile/`)

```
Analyzing mobile...
No issues found! (ran in 1.6s)
```

### Flutter test (`mobile/`)

```
+3: All tests passed!
```

(`quran_browser_page_test.dart` — 2 tests, `murajaah_page_test.dart` — 1 test.)

---

## 5. Bugs / Blockers Found

### B1 — Murajaah "Start Review" button is non-functional (UI gap, step 12)

`mobile/lib/features/murajaah/presentation/pages/murajaah_page.dart`:

```dart
floatingActionButton: FloatingActionButton.extended(
  onPressed: childId == null ? null : () {},
  label: const Text('Start Review'),
  icon: const Icon(Icons.replay),
),
```

The `onPressed` handler is an empty no-op (`() {}`). `MurajaahPage` can **display** the due queue (`murajaahDueProvider`), but there is **no UI path** to create a Murajaah session, attempt the due ayahs, and call `POST /murajaah/sessions/{id}/complete`. As a result:

- Step 12 ("Completing Murajaah updates `repetition_count`, `retention_score`, `interval_days`, and `next_revision_at`") **cannot be performed by a beta user through the app**, even though the backend engine and API fully support it (verified in §2 and §3, and locked in [MURAJAAH_ENGINE_LOCK.md](MURAJAAH_ENGINE_LOCK.md)).
- A child's due-for-revision ayahs will accumulate indefinitely with no way to review them, which also means `murajaah.due_today` on the Dashboard (step 14) will only ever grow for real users.

**Not fixed in this task** — building the Murajaah review flow UI (an analog of `HafazanPage` for revision sessions) is a new feature and is out of scope per "Do not add new feature." This is flagged here as a **beta-blocking bug** for product/engineering follow-up: the Murajaah half of the spaced-repetition loop is invisible to users until this is built.

### No other blockers found

- All other 13 steps have working API + (where applicable) UI + passing tests.
- The previously-reported "Quran routes return Unauthenticated" issue is already fixed and verified (public `GET /api/v1/surahs` and `GET /api/v1/surahs/{surah}/ayahs` work without a token).

---

## 6. Out-of-Scope Observations (not bugs, not actioned)

- `MissionDetailPage` (the custom-mission surah picker, steps 4-5) and `HafazanPage`/`DashboardPage` have no Flutter widget tests, unlike `QuranBrowserPage`/`SurahDetailPage` and `MurajaahPage`. This is a coverage gap but not one that blocks the beta journey (the underlying flows are covered server-side and the pages render without analyzer issues). Adding these was judged outside the scope of "add missing regression tests only if a gap is found" for *this* journey, since `BetaJourneySmokeTest` already closes the chained end-to-end gap at the API level — flagged here for a future task.
