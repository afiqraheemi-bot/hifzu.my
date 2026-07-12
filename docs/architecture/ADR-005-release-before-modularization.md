# ADR-005: Release Before Modularization

Status: Accepted

Date: 2026-07-12

## Context

HIFZU is approaching a release-focused phase. The current priority is product
stability: Quran correctness, Live Recitation accuracy, navigation reliability,
and complete validation across Flutter and Laravel.

Large modularization can be valuable later, but doing it before release would
increase regression risk while the product is still being hardened.

## Decision

HIFZU will release first and modularize later.

Before release, engineering work should prefer scoped fixes, consistency
cleanup, tests, and documentation over broad restructuring.

## Consequences

- Avoid large folder moves unless required for locked architecture consistency.
- Preserve routes and public APIs unless a task explicitly requires migration.
- Keep refactors small and tied to current defects or accepted architecture
  cleanup.
- Use documentation to lock decisions before changing large system boundaries.
- Post-release modularization must respect the accepted ADRs.

## Guardrails

- Do not redesign UI during architecture cleanup.
- Do not change behaviour during naming or documentation cleanup.
- Do not introduce future architecture in current production docs.
- Do not defer required correctness fixes for the sake of ideal structure.
- Every release-facing change must pass `flutter analyze`, `flutter test`, and
  `php artisan test --compact`.
