# AI Assessment Architecture

Date: 2026-06-14
Status: **Architecture proposal only — no code, migrations, controllers, or routes have been created. Nothing in this document is implemented.**
Scope: `app/Modules/AI` (currently a scaffold-only module — empty `AIServiceProvider`, empty route group, not registered in `ModulesServiceProvider`).

---

## 1. MVP Scope

**HIFZU is not a tajwid app.** The AI Assessment module's job is to answer one question: *"Did the child recite the assigned ayah range correctly, from memory, well enough to count as a successful Hafazan/Murajaah attempt?"* — not "was it pronounced according to tajwid rules."

### In scope (MVP)
- Comparing a child's spoken recitation of an assigned ayah range against the canonical `text_uthmani` for those ayahs.
- Detecting **missing ayah(s)** — an ayah in the assigned range that was not recited (or recited with near-zero overlap).
- Detecting **skipped words** — words present in the canonical text but absent from the recitation.
- Detecting **inserted words** — words present in the recitation but absent from the canonical text.
- Detecting **major reading mistakes** — word substitutions (a canonical word replaced by a materially different word).
- Calculating a **memorization accuracy score** (0–100) per ayah and per session.
- Determining a **pass/fail** status against a configurable threshold.

### Explicitly out of scope (all phases unless stated otherwise)
- Tajwid rule checking (madd length, ghunnah, qalqalah, idgham/ikhfa execution, etc.).
- Phoneme-level pronunciation scoring / accent correction.
- Tarteel/recitation speed or rhythm analysis.
- Real-time, word-by-word live feedback while reciting (Phase 3 candidate at most).
- Any feature that requires per-word or phoneme-level reference data beyond the existing `text_uthmani` (the [locked Quran dataset](QURAN_DATASET_LOCK.md) is not modified by this proposal — word tokens are derived at runtime by splitting `text_uthmani` on whitespace).

---

## 2. Architecture Overview

```mermaid
flowchart LR
    subgraph App["Mobile App"]
        REC[Recitation Recorder]
    end

    subgraph AIModule["AI Module (app/Modules/AI)"]
        API[Assessment API\nauth:sanctum + throttle:ai]
        QUEUE[Assessment Job Queue]
        STT[Speech-to-Text Provider\n(external, abstracted)]
        DIFF[Word-Diff & Scoring Engine]
        STORE[(ai_assessments\nai_assessment_ayah_results)]
    end

    subgraph Hafazan["Hafazan Module"]
        HSESSION[(hafazan_sessions)]
        HATTEMPT[(hafazan_attempts)]
    end

    subgraph Murajaah["Murajaah Module"]
        MSESSION[(murajaah_sessions)]
    end

    subgraph BankHafazan["BankHafazan Module"]
        BANK[(memorization_bank)]
    end

    REC -->|audio + session ref| API
    API --> STORE
    API --> QUEUE
    QUEUE --> STT --> DIFF
    DIFF --> STORE
    DIFF -->|accuracy, mistakes, pass/fail| HATTEMPT
    DIFF -->|accuracy, mistakes, pass/fail| MSESSION
    HATTEMPT --> BANK
    MSESSION --> BANK
    HSESSION --> HATTEMPT
```

Key principle: **the AI module produces a result; it does not own Hafazan/Murajaah completion.** `CompleteHafazanSession` and `CompleteMurajaahSession` remain the single write-path into `hafazan_sessions` / `hafazan_attempts` / `murajaah_sessions` / `memorization_bank`. The AI result is simply one possible *input* to those existing actions (replacing or supplementing the current self-reported `recalled` boolean).

---

## 3. User Flow

1. Child starts a Hafazan session as today (`StartHafazanSession`) — unchanged.
2. During the session, the child records audio of themselves reciting the assigned ayah range (one recording per ayah, or one recording for the whole range — Phase 1 supports per-ayah recordings since that maps 1:1 onto `hafazan_attempts`).
3. On finishing, the app uploads the recording(s) and calls the AI module to request an assessment, referencing the `hafazan_session_id` and the ayah(s) covered.
4. The app shows a "checking your recitation…" state and polls for the result (Phase 1 is async-poll; no streaming).
5. When the assessment completes, the app receives a per-ayah breakdown (matched / missing / skipped words / inserted words / substituted words) plus an overall accuracy score and pass/fail.
6. The app calls `CompleteHafazanSession` (existing endpoint) as today, but the `attempts[]` payload is now populated from the AI result (`recalled = pass`, `mistakes_count = skipped + inserted + substituted`, plus the AI's `accuracy_score`) instead of (or in addition to) manual self-report.
7. **Fallback:** if the AI assessment fails, times out, or is unavailable, the app falls back to the existing manual self-report flow unchanged — AI assessment is an enhancement, never a hard blocker to completing a session.
8. Murajaah follows the same pattern at step 2–7, but against `murajaah_sessions` / `CompleteMurajaahSession`.

---

## 4. API Flow & Sequence Diagram

```mermaid
sequenceDiagram
    actor Child as Child (mobile app)
    participant API as AI API\n(/api/v1/ai)
    participant Queue as Job Queue
    participant STT as STT Provider
    participant Diff as Diff/Scoring Engine
    participant DB as ai_assessments
    participant Hafazan as Hafazan API

    Child->>API: POST /assessments\n(hafazan_session_id, ayah_id, audio file)
    API->>DB: create ai_assessment (status=pending)
    API->>Queue: dispatch AssessRecitation job
    API-->>Child: 202 Accepted { assessment_id, status: pending }

    Queue->>STT: transcribe(audio)
    STT-->>Queue: transcript (Arabic text)
    Queue->>Diff: compare(transcript, canonical text_uthmani for ayah)
    Diff-->>Queue: per-ayah result (matched/skipped/inserted/substituted, accuracy, pass)
    Queue->>DB: update ai_assessment (status=completed, results)

    Child->>API: GET /assessments/{id}
    API->>DB: fetch
    API-->>Child: 200 { status: completed, overall_score, pass, ayah_results[] }

    Child->>Hafazan: POST /hafazan/sessions/{id}/complete\n(attempts derived from ayah_results)
    Hafazan-->>Child: 200 session completed (existing flow, unchanged)
```

---

## 5. Storage Model (Schema Proposal — no migrations created)

Two new tables, owned by the AI module, additive only — no existing table is altered.

### `ai_assessments`
| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `child_id` | uuid, FK → `children` | who was assessed |
| `hafazan_session_id` | uuid, FK → `hafazan_sessions`, nullable | set when triggered from Hafazan |
| `murajaah_session_id` | uuid, FK → `murajaah_sessions`, nullable | set when triggered from Murajaah |
| `surah_id` | uuid, FK → `surahs` | |
| `start_ayah` / `end_ayah` | unsigned smallint | mirrors session's range |
| `status` | string(30) | `pending` \| `processing` \| `completed` \| `failed` |
| `provider` | string(50) | e.g. `whisper-arabic-v1` — for traceability/versioning |
| `overall_accuracy_score` | decimal(5,2), nullable | weighted average across ayahs |
| `pass_status` | string(20), nullable | `pass` \| `fail`, set on completion |
| `failure_reason` | string(255), nullable | populated when `status=failed` |
| `requested_at` / `completed_at` | timestamptz | |
| `created_by` / `updated_by` / `deleted_by` | uuid, FK → `users`, nullable | matches existing convention |
| timestamps + soft deletes | | matches existing convention |

Indexes: `(hafazan_session_id)`, `(murajaah_session_id)`, `(child_id, status)`.

### `ai_assessment_ayah_results`
| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `ai_assessment_id` | uuid, FK → `ai_assessments` | |
| `ayah_id` | uuid, FK → `ayahs` | |
| `result` | string(30) | `matched` \| `missing` \| `major_mistake` |
| `accuracy_score` | decimal(5,2) | per-ayah score, 0–100 |
| `expected_word_count` | unsigned smallint | from canonical `text_uthmani` |
| `matched_word_count` | unsigned smallint | |
| `skipped_words` | jsonb, nullable | array of canonical words not recited |
| `inserted_words` | jsonb, nullable | array of extra words recited |
| `substituted_words` | jsonb, nullable | array of `{expected, actual}` pairs |
| `transcript` | text, nullable | raw STT transcript for this ayah, for review/debugging |
| timestamps | | `created_at`/`updated_at` only — immutable result rows |

Indexes: `(ai_assessment_id, ayah_id)` unique, `(ayah_id, result)`.

**Audio storage:** raw audio files are stored on existing object storage (e.g. S3/Spaces, whatever HIFZU already uses for `audio_url`-style assets), referenced by a `storage_path` on the assessment or a future `ai_assessment_audio` table — deferred to Phase 2 since Phase 1 can discard audio after transcription if storage cost/privacy is a concern (configurable retention).

---

## 6. Assessment Lifecycle

```
pending → processing → completed
                     ↘ failed
```

- **pending** — row created synchronously on `POST /assessments`; job dispatched.
- **processing** — job picked up, STT running, then diff/scoring running.
- **completed** — `overall_accuracy_score`, `pass_status`, and all `ai_assessment_ayah_results` rows are written in a single transaction.
- **failed** — STT error, timeout, unsupported audio, or empty transcript. `failure_reason` set. The mobile app must treat this the same as "no AI result" and fall back to self-report (§3 step 7). Failed assessments are retained for diagnostics, not retried automatically in Phase 1.

No "cancelled" state in Phase 1 — assessments are short-lived (single ayah range, target < 30s end-to-end).

---

## 7. Scoring Algorithm

1. **Tokenize** the canonical text: split each ayah's `text_uthmani` on whitespace → ordered list of canonical words. (Derived at runtime; the locked `quran.json` is not modified.)
2. **Normalize** both canonical words and STT transcript words to a *consonant skeleton* (strip Arabic diacritics/tatweel — the same technique already used in [QURAN_SPOT_AUDIT.md](QURAN_SPOT_AUDIT.md) to compare encodings) before comparison. This avoids penalizing the recitation for diacritic-level STT noise that has nothing to do with memorization correctness.
3. **Align** the transcript's word sequence against the canonical word sequence per ayah using a sequence-alignment algorithm (edit-distance / LCS-based alignment — same family as `diff`). This produces, per canonical word, one of:
   - **matched** — found in transcript at the expected position (within a small window).
   - **skipped** — no corresponding transcript word found.
   - **substituted** — a transcript word occupies its position but differs beyond a similarity threshold (this is a *major reading mistake*).
   Any transcript words left unaligned to a canonical word are **inserted**.
4. **Per-ayah accuracy** = `matched_word_count / expected_word_count * 100`.
5. **Missing ayah determination**: if `matched_word_count / expected_word_count < 0.30` (configurable), the entire ayah is classified `result = missing` regardless of which individual words matched — a near-empty match means the ayah wasn't recited, not that it was recited very badly.
6. **Session-level accuracy** = word-count-weighted average of per-ayah `accuracy_score` across all ayahs in the assessed range.
7. **Pass/fail**: `pass_status = pass` if session-level accuracy ≥ configured threshold (default **85%** for Hafazan "new memorization" attempts; this threshold is config-driven, not hardcoded, so Murajaah/review contexts can use a different bar later).
8. **Mistakes count** (for compatibility with existing `hafazan_attempts.mistakes_count` / `hafazan_sessions.mistakes_count`) = `skipped_words + inserted_words + substituted_words` counts summed per ayah / session.

All thresholds (missing-ayah ratio, pass threshold, substitution-similarity cutoff) live in `config('hifzu.ai')` (new config file/section, additive) — not hardcoded — so they can be tuned without code changes.

---

## 8. Result Model

Exposed to the client (via an `AssessmentResource`, proposal only) as:

```jsonc
{
  "id": "uuid",
  "status": "completed",
  "overall_accuracy_score": 92.5,
  "pass_status": "pass",
  "ayah_results": [
    {
      "ayah_id": "uuid",
      "surah_number": 1,
      "ayah_number": 5,
      "result": "matched",
      "accuracy_score": 100.0,
      "skipped_words": [],
      "inserted_words": [],
      "substituted_words": []
    },
    {
      "ayah_id": "uuid",
      "surah_number": 1,
      "ayah_number": 6,
      "result": "major_mistake",
      "accuracy_score": 75.0,
      "skipped_words": ["ٱلصِّرَٰطَ"],
      "inserted_words": [],
      "substituted_words": [{"expected": "ٱهْدِنَا", "actual": "ٱهْدِنَآ"}]
    }
  ]
}
```

This is the shape that the app maps into the existing `CompleteHafazanSession` / `CompleteMurajaahSession` request payloads (§9, §10) — it is **not** a replacement for `HafazanAttempt`/`HafazanSession`, it's an input to them.

---

## 9. Integration with Hafazan

- **No changes to `hafazan_sessions` or `hafazan_attempts` schema are required for Phase 1.** The existing columns already accommodate AI-derived data:
  - `hafazan_attempts.attempt_type` — Phase 1 adds a new value `ai_recitation` alongside the existing `recall` (no migration needed; it's a free-text `string(30)`, but the allowed-values list in validation/docs should be updated).
  - `hafazan_attempts.result` — AI-derived attempts use `recalled` / `needs_work` exactly as today, set from `ai_assessment_ayah_results.result` (`matched`→`recalled`, `missing`/`major_mistake`→`needs_work`).
  - `hafazan_attempts.accuracy_score` and `mistakes_count` — populated directly from the AI result instead of the hardcoded `100`/`0` in `CompleteHafazanSession::execute()`.
  - `hafazan_attempts.metadata` (jsonb) — stores a reference to the `ai_assessment_id` and per-word diff details (`skipped_words`/`inserted_words`/`substituted_words`), so the full AI breakdown is auditable per attempt without a join.
- **Flow:** `POST /api/v1/ai/assessments` is called *before* `CompleteHafazanSession`. The app waits for the assessment result, then builds the `attempts[]` array for `CompleteHafazanSession` using the AI result (`recalled = (result == 'matched')`, `mistakes_count`, `accuracy_score`). `CompleteHafazanSession::validateAttempts()` and the rest of `CompleteHafazanSession::execute()` (XP, `ReviewMemorizationBankEntry`, `RecordChildProgress`) run **unchanged**.
- If AI assessment is unavailable, the app sends the same payload shape it sends today (manual `recalled` booleans) — `CompleteHafazanSession` cannot tell the difference and requires no changes either way.

---

## 10. Integration with Murajaah

- Same pattern as Hafazan: `POST /api/v1/ai/assessments` with `murajaah_session_id`, result feeds `CompleteMurajaahSession`'s `accuracy_score` / `mistakes_count` fields on `murajaah_sessions` (both already exist in the schema, no migration needed).
- Downstream effect: `murajaah_sessions.accuracy_score` / `mistakes_count` already feed `memorization_bank` (via the spaced-repetition engine — `ease_factor`, `interval_days`, `retention_score`, `next_revision_at`). **Phase 1 does not change the spaced-repetition formulas** — it only changes *where the accuracy/mistakes numbers come from* (AI vs. self-report). Any tuning of how AI-derived accuracy affects `ease_factor`/intervals differently from self-reported accuracy is a **Phase 2+** decision, out of scope here.

---

## 11. Endpoint Proposal (no controllers created)

All under the existing `app/Modules/AI/routes/api.php` group: `auth:sanctum` + `throttle:ai`, prefix `api/v1/ai`, name `api.v1.ai.`.

| Method | Path | Purpose |
|---|---|---|
| `POST` | `/assessments` | Create an assessment job. Body: `hafazan_session_id` *or* `murajaah_session_id`, `ayah_id`, `audio` (multipart file). Returns `202` + assessment `id` and `status: pending`. |
| `GET` | `/assessments/{id}` | Poll status/result. Returns current `status` and, when `completed`, the full result model (§8). |
| `GET` | `/assessments?hafazan_session_id=...` | List assessments for a session (for re-checking history / debugging). |

**Authorization:** an assessment can only be created/viewed for a `child_id` the authenticated user owns — same `userOwnsChild`-style check used by Hafazan/Murajaah policies (no new authorization model needed, reuse existing pattern).

**Known pre-existing gap (carried forward, must fix before beta):** the `throttle:ai` rate limiter referenced in `app/Modules/AI/routes/api.php` is **not yet defined** anywhere (see prior beta audit). AI assessment calls are the most expensive/abusable endpoints in the app (external STT cost per call) — this limiter **must** be defined before any AI endpoint goes live, with a stricter rate than `throttle:auth` (e.g. a handful of assessments per child per minute).

---

## 12. Phase Breakdown

### Phase 1 (Beta) — MUST be built before beta
- Register `app/Modules/AI` in `ModulesServiceProvider` (currently unregistered).
- Define the `throttle:ai` rate limiter (currently referenced but missing).
- `ai_assessments` + `ai_assessment_ayah_results` tables (schema as §5).
- One external STT provider integration, abstracted behind a contract (e.g. `TranscriptionProvider`) so the provider can be swapped without touching the diff/scoring engine.
- Word-diff & scoring engine per §7 (consonant-skeleton normalization, alignment, missing/skipped/inserted/substituted classification, accuracy + pass/fail).
- `POST /assessments` + `GET /assessments/{id}` endpoints, async via queue.
- `config('hifzu.ai')` for thresholds (missing-ayah ratio, pass threshold, substitution similarity).
- Mandatory **fallback path**: if AI assessment is not requested, fails, or times out, the existing manual self-report `CompleteHafazanSession`/`CompleteMurajaahSession` flow continues to work exactly as today — AI is additive, not a hard dependency for session completion.
- One recording per ayah (simplifies alignment — no need to segment a multi-ayah recording).
- Basic audit fields: `provider`, `metadata` referencing `ai_assessment_id` on `hafazan_attempts`.

### Phase 2 — post-launch, planned
- Multi-ayah single-recording support (requires segmenting a longer recording into per-ayah boundaries before diffing — a materially harder STT/alignment problem).
- Repetition-aware assessment (a child may retry an ayah multiple times within one attempt; Phase 1 takes the single recording as-is).
- Configurable pass thresholds per child/grade/age band.
- Tuning how AI-derived `accuracy_score`/`mistakes_count` differentially affect `memorization_bank.ease_factor`/`interval_days` vs. self-reported values.
- Audio retention policy / storage table (`ai_assessment_audio`) if audio needs to be kept for review (e.g. teacher spot-checks) rather than discarded post-transcription.
- Retry/backoff for transient STT failures.
- Multiple STT provider support / provider selection per locale.

### Phase 3 — future / exploratory
- Optional, clearly-separated tajwid-adjacent feedback as an **opt-in** feature distinct from the core memorization score (must not affect `accuracy_score`/`pass_status` used by Hafazan/Murajaah).
- Real-time/streaming feedback during recitation (word-by-word highlighting as the child recites).
- On-device/offline assessment (no external STT round-trip).
- Personalized recommendations driven by AI assessment history (e.g. "you frequently substitute X for Y — focus practice here") — this is the eventual purpose of the currently-empty `app/Modules/AI` "recommendation" comment, but depends on Phase 1/2 data existing first.

---

## 13. What MUST Exist Before Beta vs. What Can Wait

### MUST (blocking beta launch of AI Assessment)
1. `app/Modules/AI` registered in `ModulesServiceProvider`.
2. `throttle:ai` limiter defined.
3. `ai_assessments` / `ai_assessment_ayah_results` migrations + models + repositories.
4. One working STT provider integration behind an abstraction.
5. Word-diff/scoring engine implementing missing-ayah, skipped/inserted/substituted-word detection, accuracy score, pass/fail.
6. `POST /assessments`, `GET /assessments/{id}` endpoints with `userOwnsChild`-style authorization.
7. Config-driven thresholds (`hifzu.ai`).
8. Fallback to existing self-report flow on any AI failure — Hafazan/Murajaah completion must never hard-depend on AI.

### CAN WAIT (post-launch)
1. Multi-ayah / multi-segment recordings.
2. Repetition-aware re-assessment within a single attempt.
3. Per-child/age-band configurable thresholds.
4. Differentiated spaced-repetition tuning based on AI vs. self-report accuracy.
5. Audio retention/storage table and review tooling.
6. Retry/backoff and multi-provider support.
7. Any tajwid-adjacent feedback (Phase 3, opt-in, separate from core scoring).
8. Real-time streaming feedback.
9. Recommendation engine.

---

## 14. Relationship to Existing Locked/Audited Data

This proposal does not require any change to the [locked Quran dataset](QURAN_DATASET_LOCK.md). The word-diff engine consumes `ayahs.text_uthmani` **read-only**, tokenizing at runtime — consistent with §6 of the lock document ("the single-JSON-file + `updateOrCreate` seeder design" is untouched). If Phase 2/3 ever requires per-word reference data (e.g. pre-tokenized word lists, word-level audio alignment for tajwid features), that would be a **new, additive dataset/table** proposal requiring its own audit — not a modification to `quran.json`.
