# ADR-004: No Batch Recitation

Status: Accepted

Date: 2026-07-12

## Context

Earlier architecture included batch-style recitation concepts: record first,
upload or process later, then show assessment. That model creates delayed
feedback and duplicates the recitation experience.

HIFZU's core product promise is realtime memorisation support. The learner
should see progress and correction while reciting, not only after submitting a
recording.

## Decision

HIFZU does not use batch recitation as a product engine.

Live Recitation is the only recitation engine. It listens in realtime, updates
word state during recitation, and produces the result from the same session
state.

## Consequences

- Upload-audio assessment is not a parallel recitation path.
- Result screens must be derived from Live Recitation session state.
- Retry must restart Live Recitation, not switch to a legacy engine.
- Next-ayah continuation must create a fresh Live Recitation session.
- Legacy batch names and comments should be removed when touched by scoped work.

## Guardrails

- Do not reintroduce batch assessment under a new name.
- Do not add another transcription surface below the Quran.
- Do not maintain separate batch scoring logic.
- Do not create feature folders that imply batch recitation ownership.
- Runtime lifecycle fixes belong in Live Recitation.
