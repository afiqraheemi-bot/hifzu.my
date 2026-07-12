# ADR-002: One Quran Source

Status: Accepted

Date: 2026-07-12

## Context

HIFZU stores the Quran corpus in `database/seeders/data/quran.json`. The corpus
contains 114 surahs and 6,236 ayahs in Uthmani script. It is verified and
documented in the Quran dataset lock and related audit reports.

Matching, display, and product behaviour depend on a stable Quran source. Any
silent edit to the Quran corpus can create display mismatch, matching errors,
and religious correctness risk.

## Decision

HIFZU has one Quran source of truth:

`database/seeders/data/quran.json`

Application code must never modify Quran source text. Normalisation is allowed
only as comparison logic and must not alter rendered Quran text or the locked
dataset.

## Consequences

- Quran display must render from the canonical source.
- Normalised forms are derived at runtime or in test-only scans.
- Quran source changes require explicit approval and a documented audit.
- Matching fixes must be implemented in normalisation, sequencing, or runtime
  logic, not by editing Quran data.
- Tests must protect token alignment and display-token consistency.

## Guardrails

- Do not edit `database/seeders/data/quran.json` for feature work.
- Do not strip harakat, waqf marks, or Uthmani marks from display text.
- Do not replace the Quran corpus with another provider silently.
- Do not store corrected Quran variants in feature code.
- Any approved Quran source change must update checksum and audit documents.
