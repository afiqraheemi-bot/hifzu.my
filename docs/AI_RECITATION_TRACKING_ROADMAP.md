# AI Recitation Tracking Roadmap

Date: 2026-06-15
Status: **Roadmap proposal only — no code, migrations, controllers, routes, or mobile screens have been created. Nothing in this document is implemented.**
Scope: defines a three-phase path from the current beta (manual recall only) through post-hoc AI assessment to live, word-by-word "Tarteel Mode" recitation tracking.

---

## 0. Constraints (binding for this entire document)

- **Do not implement now.** This is a planning document; no Phase 1, 2, or 3 work starts from this doc alone.
- **Do not modify existing architecture.** The current Hafazan/Murajaah session/attempt models, `CompleteHafazanSession`, `CompleteMurajaahSession`, the spaced-repetition engine ([MURAJAAH_ENGINE_LOCK.md](MURAJAAH_ENGINE_LOCK.md)), gamification XP rules ([GAMIFICATION_LOCK.md](GAMIFICATION_LOCK.md)), and the Quran dataset ([QURAN_DATASET_LOCK.md](QURAN_DATASET_LOCK.md)) are unchanged by any phase described here. Where Phase 2/3 propose new tables or fields, they are additive only, following the same proposal pattern as [AI_ASSESSMENT_ARCHITECTURE.md](AI_ASSESSMENT_ARCHITECTURE.md).
- **Manual recall buttons always work.** "I recalled it" / "Needs work" remain the primary, always-available completion path in every phase. AI tracking is layered on top of — never a replacement for, or hard dependency of — manual self-report.
- **Phase 3 ("Tarteel Mode") is post-beta** and requires explicit approval (a dedicated architecture proposal, reviewed and signed off, at the depth of [AI_ASSESSMENT_ARCHITECTURE.md](AI_ASSESSMENT_ARCHITECTURE.md)) before any design or implementation work begins. Nothing in §4 is authorization to build it.

---

## 1. Phase 1 (Beta) — Manual Flow Only

### 1.1 Scope

- **Manual Hafazan flow only.** The child recites, then taps "I recalled it" / "Needs work" as today. No audio is recorded, no AI involvement.
- **Existing Murajaah flow only.** The Murajaah session launch flow (review queue → session → manual recall → complete → refresh due queue/dashboard) is the full feature set for beta — no AI involvement here either.
- This phase is, deliberately, **the current shipped state**. It exists in this roadmap as the explicit baseline that Phase 2 is additive on top of, and as the permanent fallback for Phase 2 and Phase 3.

### 1.2 Required APIs

None. No new endpoints for Phase 1 — this phase is the existing `hafazan`/`murajaah` API surface, unchanged.

### 1.3 Flutter State Management

None new. Existing `HafazanFlowController` and `MurajaahFlowController` (`AsyncNotifier`-based, Riverpod) cover the full beta flow: attempt → mark recall → next/complete → invalidate due queue/dashboard.

### 1.4 Audio Pipeline

None. No microphone access, no audio capture, storage, or transmission in Phase 1.

### 1.5 Risks

- Minimal — this is the already-validated baseline (see [HIFZU_E2E_BETA_SMOKE_TEST.md](HIFZU_E2E_BETA_SMOKE_TEST.md)). The only "risk" is treating this phase as anything other than the stable fallback that Phases 2–3 must degrade to.

### 1.6 Cost Considerations

None — no STT, no storage, no additional infrastructure.

### 1.7 Performance Targets

Existing targets only (session screens load/respond at normal UI latency; no audio-related budget).

### 1.8 Privacy Requirements

None beyond what already exists — no audio or biometric voice data is collected, stored, or transmitted in Phase 1.

---

## 2. Phase 2 — Post-Completion AI Assessment

> Builds directly on the pipeline already proposed in [AI_ASSESSMENT_ARCHITECTURE.md](AI_ASSESSMENT_ARCHITECTURE.md). This section narrows that proposal to the specific beta-plus scope requested here and adds the fields/states needed for pass/fail + confidence + mistake positions.

### 2.1 Scope

- **Record audio after Hafazan completion.** The child completes the Hafazan attempt via the existing manual flow (Phase 1, unchanged); *afterwards*, the app optionally records the child reciting the same ayah range for AI assessment. Completion is never blocked on this recording.
- **AI assessment endpoint returns:**
  - **pass/fail** — `pass_status` (`pass`/`fail`), per [AI_ASSESSMENT_ARCHITECTURE.md §7](AI_ASSESSMENT_ARCHITECTURE.md#7-scoring-algorithm)/§8.
  - **confidence score** — `confidence_score` (0–100), a *new* field reflecting how much the assessment engine trusts its own transcript (e.g. STT per-word confidence), distinct from accuracy. Low confidence (noisy audio, very quiet recitation) is surfaced as "couldn't verify — try again," not as a poor score.
  - **mistake positions** — `ayah_results[].mistake_positions`, a *new* lightweight array of zero-based word indices (into that ayah's `text_uthmani.split(' ')` tokenization) marking roughly where a skipped/inserted/substituted word was detected, without requiring the mobile UI to consume the full `skipped_words`/`inserted_words`/`substituted_words` breakdown from §8.
- **No real-time tracking.** Audio is recorded in full (per ayah, consistent with [AI_ASSESSMENT_ARCHITECTURE.md §12](AI_ASSESSMENT_ARCHITECTURE.md#12-phase-breakdown) Phase 1) and submitted as a single file after the fact.
- **No tajwid scoring.** Pronunciation/articulation rules are not assessed — consistent with [AI_ASSESSMENT_ARCHITECTURE.md §1](AI_ASSESSMENT_ARCHITECTURE.md#1-mvp-scope).

### 2.2 Required APIs

Reuses [AI_ASSESSMENT_ARCHITECTURE.md §11](AI_ASSESSMENT_ARCHITECTURE.md#11-endpoint-proposal-no-controllers-created) with two additive response fields:

| Method | Path | Notes |
|---|---|---|
| `POST` | `/api/v1/ai/assessments` | Unchanged shape: `hafazan_session_id` (Murajaah not in scope for Phase 2 per §1.1 — AI assessment is requested only after a Hafazan completion), `ayah_id`, `audio` (multipart). Returns `202` + `id` + `status: pending`. |
| `GET` | `/api/v1/ai/assessments/{id}` | Adds `confidence_score` (decimal 0–100, nullable until `completed`) and `ayah_results[].mistake_positions` (array of word-indices, empty when `result: matched`) to the §8 response shape. |

Schema additions (additive, no migration to existing tables): `ai_assessments.confidence_score`, `ai_assessment_ayah_results.mistake_positions` (jsonb array of ints), per [AI_ASSESSMENT_ARCHITECTURE.md §5](AI_ASSESSMENT_ARCHITECTURE.md#5-storage-model-schema-proposal--no-migrations-created).

All "MUST before beta-plus" prerequisites from [AI_ASSESSMENT_ARCHITECTURE.md §13](AI_ASSESSMENT_ARCHITECTURE.md#13-what-must-exist-before-beta-vs-what-can-wait) apply (module registration, `throttle:ai` limiter, STT provider, word-diff engine, config-driven thresholds, fallback path).

### 2.3 Flutter State Management

New, *additive* states layered after the existing `HafazanFlowController` completion (Phase 1's `complete()` already ran and the session is closed):

```
(Hafazan session already completed via existing manual flow)
  → ai_prompt            (optional: "Want AI to double-check this recitation?")
  → recording            (mic active, recording the same ayah range)
  → recorded             (stopped; preview / re-record / discard)
  → uploading            (POST /assessments)
  → checking             (poll GET /assessments/{id})
  → result_ready         (pass/fail + confidence + mistake_positions shown as a read-only annotation on the already-completed attempt)
  → result_failed        (status: failed, or confidence_score below configured floor → "couldn't verify, attempt already saved")
```

Implementation notes:
- Modeled as a separate, new `AsyncNotifier` (e.g. `HafazanRecitationCheckController`) that takes a *completed* `hafazan_session_id`/`hafazan_attempt_id` as input — it does not extend or modify `HafazanFlowController`.
- Every state except `ai_prompt`/`recording`/`recorded` is dismissible without side effects — since the underlying attempt is already saved via Phase 1's flow, there is nothing to "fall back" to except closing this optional panel.
- `result_ready` is purely informational in Phase 2 (annotates the existing attempt with AI feedback); it does not re-open or mutate `hafazan_attempts`/`memorization_bank` — those were already finalized by the existing `CompleteHafazanSession` call.

### 2.4 Audio Pipeline

```
Mic capture (per-ayah, full recording)
  → local temp file (device storage)
  → multipart upload → POST /api/v1/ai/assessments
  → server: ai_assessments row (status=pending) + job dispatch
  → queue worker: STT transcription → word-diff/scoring (§7 of AI_ASSESSMENT_ARCHITECTURE.md)
  → ai_assessments + ai_assessment_ayah_results rows updated (status=completed, pass_status, confidence_score, mistake_positions)
  → mobile polls GET /assessments/{id} → result_ready
  → local temp audio file deleted after successful upload (configurable retention server-side, see §2.8)
```

### 2.5 Risks

- **Confidence score semantics**: depends on the chosen STT provider exposing per-word/segment confidence; if unavailable, must be approximated (transcript-length heuristics, signal quality) and validated before finalizing the field.
- **Mistake-position indexing**: must use the exact same tokenization as the diff engine (`text_uthmani.split(' ')`) — any future tokenization change (pause marks, multi-part words) must keep mobile rendering and backend indices in sync.
- **Recording prompted post-completion**: since the Hafazan attempt is already saved (Phase 1 flow), there's a UX risk of the AI check feeling like a "second, disconnected step" — must be framed as optional feedback, not part of completing the session.
- **Adoption risk**: because Phase 2 is opt-in and post-completion, usage data may be sparse initially — useful to track opt-in rate before considering Phase 3 investment.

### 2.6 Cost Considerations

- **Per-attempt STT cost**: one transcription per recorded ayah, only when the child opts in — cost scales with opt-in rate, not with total Hafazan attempts.
- **Storage**: temporary audio storage during the pending→completed window; per [AI_ASSESSMENT_ARCHITECTURE.md §5](AI_ASSESSMENT_ARCHITECTURE.md#5-storage-model-schema-proposal--no-migrations-created), audio can be discarded post-transcription (configurable retention) to keep storage cost near-zero.
- **Queue/compute**: a modest async worker capacity increase proportional to opt-in volume — no always-on streaming infrastructure needed (that's Phase 3).

### 2.7 Performance Targets

- `POST /assessments` → `202 Accepted`: < 1s (synchronous row creation + job dispatch only).
- End-to-end `pending` → `completed`: target < 30s for a single ayah (per [AI_ASSESSMENT_ARCHITECTURE.md §6](AI_ASSESSMENT_ARCHITECTURE.md#6-assessment-lifecycle), "target < 30s end-to-end" for short assessments).
- Mobile polling interval: e.g. every 2–3s while in `checking`, with a client-side timeout (e.g. 60s) that transitions to `result_failed` → fallback messaging.

### 2.8 Privacy Requirements

- **Audio is child voice data** — treat as sensitive personal data regardless of jurisdiction-specific classification (e.g. COPPA-adjacent considerations for under-13 users).
- **Opt-in, not default**: recording only occurs if the user (parent/guardian/account holder, depending on account type per [STUDENT_ACCOUNT_ARCHITECTURE.md](STUDENT_ACCOUNT_ARCHITECTURE.md)) explicitly enables the "AI recitation check" feature — never silently recorded.
- **Minimal retention**: audio discarded after transcription by default (configurable); only the derived results (`pass_status`, `confidence_score`, `mistake_positions`, transcript text) are retained, per [AI_ASSESSMENT_ARCHITECTURE.md §5](AI_ASSESSMENT_ARCHITECTURE.md#5-storage-model-schema-proposal--no-migrations-created).
- **Transmission**: audio uploaded over TLS to the existing authenticated API (`auth:sanctum`), authorized via the existing `userOwnsChild`-style check — no new authorization model.
- **Third-party STT provider**: whichever provider is selected must be evaluated for its own data-handling/retention policy for child voice data before integration — this is a Phase 2 prerequisite, not a Phase 3 concern.

---

## 3. Phase 3 — "Tarteel Mode" (Real-Time Recitation Tracking)

> **Post-beta. Placeholder for future scoping only — not a build plan.** Requires a dedicated architecture proposal, reviewed and approved, before any design or implementation work begins (see §0).

### 3.1 Scope (as requested)

- **Blank ayah mode** — ayah text starts hidden; the child recites from memory with nothing shown.
- **Real-time recitation tracking** — the app listens continuously as the child recites, rather than recording-then-submitting (Phase 2's model).
- **Word/ayah alignment** — the live transcript is aligned word-by-word against the expected ayah text as the child speaks.
- **Reveal text progressively** — each correctly recited word is revealed in place, in sync with the recitation.
- **Stop/highlight on mismatch** — when the live transcript diverges from the expected next word(s) beyond tolerance, progression pauses ("stuck"), and the mismatched/stuck segment is **highlighted in red**.
- **Vibrate when stuck** — haptic feedback on mobile when the "stuck" state is entered.
- **Continue after correction** — once the child self-corrects (recites the expected word), tracking resumes and progressive reveal continues.

### 3.2 Required APIs (preliminary)

Phase 2's request/poll model (full audio → async result, tens of seconds) cannot support sub-second word-level feedback. Phase 3 would need a **streaming** channel — a new, separate component, not a modification of Phase 2's batch pipeline:

- A streaming endpoint (e.g. WebSocket `wss://.../api/v1/ai/recitations/stream`, or chunked HTTP), opened per live-tracking attempt:
  - Client → server: small audio chunks (~200–500ms) tagged with `hafazan_session_id`, `ayah_id`, and current expected-word index.
  - Server → client: incremental events — `word_matched` (index → advance reveal), `word_mismatch` (index → enter "stuck", trigger highlight + vibration signal), `word_recovered` (resume from corrected word).
- **Session-scoped streaming state**: server must track "current expected word index" per active stream — a new stateful service, distinct from Phase 2's stateless per-request `ai_assessments` jobs.
- **Final summary event** on ayah completion (matched/stuck counts, duration) — potentially mappable into the same `ai_assessment_ayah_results`-shaped record as Phase 2 for reporting consistency, but this needs validation once a streaming engine exists.
- **Fallback contract** (unchanged principle): on stream error/timeout/disconnect, the app drops back to Phase 1's manual flow (full ayah text shown, manual recall buttons) — never blocks completion.

### 3.3 Flutter State Management (preliminary)

```
blank                 (ayah text hidden, mic listening, nothing revealed)
  → revealing         (each correctly-recited word revealed in sync with audio)
  → stuck             (mismatch detected: segment highlighted red, device vibrates)
       → revealing    (self-correction detected → resume reveal)
  → ayah_complete     (all words revealed → standard recall confirmation, same as Phase 1/2)
  → stream_failed     (connection/timeout at any point) → manual_fallback (full text shown, existing recall buttons)
```

Open questions for the future proposal (not answered here):
- Timeout for `stuck` before falling back automatically.
- Whether the child can manually skip a stuck word vs. waiting for self-correction.
- Whether repeated sticking on the same word counts toward `mistakes_count` once or multiple times.
- Vibration must be a user-configurable setting (device/context/accessibility).

### 3.4 Audio Pipeline (preliminary)

```
Continuous mic capture (streaming, ~200-500ms chunks)
  → client-side buffering/encoding (e.g. Opus)
  → WebSocket/streaming upload → low-latency STT (different provider/tier than Phase 2's batch STT)
  → incremental transcript → streaming word-alignment engine (expected-next-word matching with hesitation/repetition tolerance)
  → event stream back to client (word_matched/word_mismatch/word_recovered)
  → client renders reveal/highlight/vibration in real time
  → on ayah/session end: final summary event, stream closed, no raw audio persisted beyond the session (see §3.8)
```

This is **new engineering**, not a reuse of Phase 2's batch diff engine — though it should share Phase 2's normalization approach (consonant-skeleton comparison) for consistency.

### 3.5 Risks

- **Latency**: word-level feedback needs round-trips well under ~300ms to feel "live" — requires a streaming-capable, low-latency STT provider, likely different from Phase 2's batch provider.
- **Connectivity**: continuous streaming requires a stable connection for the full recitation; mobile/shared data plans (common for the target demographic) make reliability a major design constraint.
- **Alignment robustness**: real children hesitate, repeat words, self-correct mid-word — the incremental alignment engine must tolerate this without false "stuck" triggers, which is a much harder problem than Phase 2's complete-transcript diff.
- **Hard dependency on Phase 2**: Phase 3 assumes Phase 2's tokenization, normalization, and fallback conventions are stable in production first — should not start until Phase 2 has shipped and been validated.
- **Engineering scope**: a new stateful streaming service is a different operational profile (always-on connections, server-side session state) than the existing queue-based, stateless API — meaningful new infrastructure to operate and monitor.

### 3.6 Cost Considerations

- **Streaming STT cost** is typically priced per-minute of continuous audio, not per-attempt — likely an order of magnitude higher per session than Phase 2's single-shot transcription. Needs a cost model (expected sessions/day × average session length × provider per-minute rate) before approval.
- **Infrastructure**: new always-on streaming service/connections (WebSocket gateway, session-state store) add ongoing operational cost beyond the existing queue workers.
- **Device cost**: continuous audio capture/streaming increases battery and mobile data usage significantly versus Phase 2's record-once model — a product tradeoff to evaluate, not just an infra cost.

### 3.7 Performance Targets (preliminary)

- Word-match/mismatch event latency: target < 300ms from spoken word to client-side event (the core "feels live" requirement).
- Stream setup time: < 1s from "start Tarteel Mode" tap to `blank` state being interactive.
- Reconnect/fallback: if no event received within a configurable window (e.g. 2-3s), surface a "checking connection…" indicator; if it persists (e.g. 8-10s), transition to `stream_failed` → manual fallback.

### 3.8 Privacy Requirements (preliminary)

- **Continuous audio capture is more sensitive** than Phase 2's discrete recordings — clear, explicit, separate opt-in for "Tarteel Mode" beyond Phase 2's AI-check opt-in (a parent/guardian enabling Phase 2 does not imply consent for continuous live listening).
- **No persistent raw audio storage** by default — streamed chunks are processed and discarded; only the final summary (matched/stuck counts, duration) is retained, mirroring Phase 2's minimal-retention principle.
- **Clear in-session indication** that the microphone is actively listening (visual indicator), especially important given the child user base.
- **Same authorization model** as Phase 1/2 (`auth:sanctum` + `userOwnsChild`-style checks) extended to the streaming connection — no new auth model, but session/connection authorization must be validated for a long-lived connection, not just a single request.
- **Provider data-handling review**: a streaming STT provider's data retention/training-data policies need separate evaluation from Phase 2's batch provider — even if the same vendor, streaming contracts often have different default retention terms.

---

## 4. Summary Decision Table

| | Phase 1 (Beta) | Phase 2 | Phase 3 — Tarteel Mode |
|---|---|---|---|
| Trigger | Existing manual Hafazan/Murajaah flow | Optional, after Hafazan completion | New "Tarteel Mode" entry point |
| Audio model | None | Record full ayah, submit after the fact | Continuous streaming |
| Feedback timing | Immediate (manual) | Async, seconds to ~30s | Live, sub-second |
| New APIs | None | 2 additive fields on existing proposed endpoints | New streaming endpoint + session-state service |
| New Flutter states | None | `ai_prompt → recording → uploading → checking → result_ready/result_failed` | `blank → revealing ↔ stuck → ayah_complete/stream_failed` |
| Tajwid scoring | No | No | No (still out of scope per [AI_ASSESSMENT_ARCHITECTURE.md §1](AI_ASSESSMENT_ARCHITECTURE.md#1-mvp-scope)) |
| Manual recall buttons | Primary | Unaffected (already completed before AI check) | Fallback on stream failure |
| Cost profile | None | Per opt-in attempt, batch STT | Per-minute streaming STT + new infra |
| Approval status | Current shipped baseline | Builds on proposed AI_ASSESSMENT_ARCHITECTURE.md | **Not approved** — requires dedicated proposal |
