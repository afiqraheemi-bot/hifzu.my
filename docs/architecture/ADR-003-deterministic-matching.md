# ADR-003: Deterministic Matching

Status: Accepted

Date: 2026-07-12

## Context

Live Recitation compares Quran text with speech-to-text output. Uthmani Quran
orthography differs from modern Arabic STT output in known ways, including
dagger alef, hamzah, alif waslah, ta marbutah, alif maqsurah, waqf forms, and
muqattaat.

HIFZU must improve real-world matching accuracy without hiding mistakes or
loosening correctness.

## Decision

Quran matching must be deterministic.

Allowed matching improvements:

- Context-aware Quran normalisation.
- Corpus-derived lexical rules.
- Explicit waqf handling.
- Tested handling of known Uthmani-to-modern Arabic STT differences.
- Sequencer improvements for repeat, restart, pause, skipped word, and extra
  word scenarios.

Disallowed matching approaches:

- Fuzzy matching as a general fallback.
- Broad global replacement rules that corrupt ordinary Quran words.
- Guess-based acceptance of wrong words.
- Mode-specific matching shortcuts.

## Consequences

- Every accepted normalisation rule must be explainable.
- Matching changes must include focused tests and regression cases.
- False positives are treated as high risk.
- Accuracy work happens before advanced Tajwid assessment.
- Display text remains untouched even when comparison text is normalised.

## Guardrails

- Do not globally loosen matching thresholds.
- Do not accept incorrect recitation to improve apparent pass rate.
- Do not use normalised text for Quran rendering.
- Do not expand muqattaat from normalised token text alone.
- Do not add broad regex rules when a narrow lexical rule is safer.
