# ADR-001: One Live Recitation Engine

Status: Accepted

Date: 2026-07-12

## Context

HIFZU supports three learning modes: Mutalaah, Hafazan, and Murajaah. Earlier
iterations contained multiple recitation concepts and legacy names, including
batch-style assessment and AI recitation flows.

The product architecture is now locked around one realtime recitation runtime.
Live Recitation is responsible for listening, matching, sequencing, scoring,
retry, result display, and next-ayah continuation.

## Decision

HIFZU has one recitation engine: Live Recitation.

Mutalaah, Hafazan, and Murajaah must all use the same Live Recitation engine
path. Mode-specific behaviour is presentation and configuration only. Examples:

- Mutalaah may show the Quran openly.
- Hafazan may hide or reveal words progressively.
- Murajaah may support revision-specific presentation.

The controller lifecycle, websocket runtime, microphone handling, sequencer,
matching, completion, retry, and result calculation remain shared.

## Consequences

- Recitation bugs are fixed once in Live Recitation, then benefit all modes.
- New recitation behaviour must not create a second engine.
- Legacy batch or upload-based recitation paths must not be reintroduced.
- Tests that affect runtime correctness should cover all affected modes.
- Architecture names should use `live_recitation` unless preserving a stable
  public API requires otherwise.

## Guardrails

- Do not duplicate Quran rendering as a separate transcription.
- Do not fork matching logic by mode.
- Do not create Hafazan-only or Murajaah-only engine workarounds.
- Do not introduce a batch recitation engine.
- Validate with `flutter analyze`, `flutter test`, and
  `php artisan test --compact`.
