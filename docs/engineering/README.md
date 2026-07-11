# HIFZU Engineering Standards

This document defines the current engineering standard for HIFZU. It describes
the production architecture as it exists today and must not be used to introduce
unapproved future architecture.

## 1. Definition of Done

A task is done only when all applicable items are complete:

- The requested behaviour is implemented without unrelated redesign or refactor.
- Existing production architecture is preserved.
- Live Recitation remains the single recitation engine.
- Quran source data is not modified.
- Quran rendering uses the approved HIFZU Quran typography and layout patterns.
- Matching changes remain deterministic.
- No fuzzy matching is introduced.
- UI changes follow the HIFZU Design System.
- New or changed behaviour has focused tests.
- Regression-sensitive flows are manually or automatically checked.
- `flutter analyze` passes.
- `flutter test` passes.
- `php artisan test --compact` passes.
- The commit message describes the actual change.

## 2. Architecture Principles

- HIFZU is a learner-focused Quran memorisation product.
- The app must optimise for calm, accurate, repeatable learning flows.
- Live Recitation is the single recitation engine for Mutalaah, Hafazan, and
  Murajaah.
- Legacy batch, upload, and duplicate assessment paths must not be reintroduced.
- Quran source data is canonical and must never be edited as part of feature or
  matching work.
- Normalisation is comparison-only. It must never alter rendered Quran text.
- Route names and public APIs should remain stable unless a task explicitly
  requires migration.
- Shared behaviour belongs in core or the owning feature, not copied between
  flows.
- Backend and Flutter validation must both remain healthy before release.

## 3. Live Recitation Principles

- Live Recitation is the main and only recitation engine.
- The Quran text itself is the live progress display.
- Do not render duplicate Quran transcription below the Quran.
- Each displayed Quran word may be pending, current, correct, incorrect, or
  skipped.
- Matching must be deterministic and explainable.
- Do not add fuzzy matching.
- Do not globally loosen Quran matching rules.
- Orthographic normalisation must be narrow, corpus-aware, and tested.
- Muqattaat expansion must be context-aware by surah, ayah, token index, and raw
  Quran token.
- Waqf handling must support valid end-of-ayah pronunciation without changing
  Quran source text.
- Repetition and self-correction must be handled inside the Live Recitation
  sequencer, not by creating another engine.
- Scoring, retry, result screen, and next-ayah continuation must use the same
  engine state.

## 4. Coding Standards

- Prefer existing patterns, providers, services, widgets, and route conventions.
- Keep changes scoped to the task.
- Do not perform opportunistic refactors during a feature freeze.
- Use clear names that describe current architecture.
- Remove obsolete comments when the code they describe no longer exists.
- Comments should explain non-obvious decisions, not restate code.
- Quran normalisation functions must clearly distinguish comparison text from
  display text.
- Avoid broad regex rules for Quran matching when a deterministic lexical table
  or context key is safer.
- Keep UI components consistent with HIFZU Design System tokens and components.
- Do not add dependencies unless the task truly requires them.

## 5. Testing Standards

- Every feature or behaviour change requires:
  - `flutter analyze`
  - `flutter test`
  - `php artisan test --compact`
- Quran matching changes require focused unit tests for normalisation and
  sequencing.
- Quran display changes require token alignment validation across all 6,236
  ayat.
- Flow changes must cover Mutalaah, Hafazan, and Murajaah when Live Recitation
  behaviour is affected.
- Regression tests should protect previously fixed recitation cases.
- Backend normalisation changes must be mirrored in PHP tests when applicable.
- Test names should describe the user-visible behaviour or correctness rule.

## 6. Naming Conventions

- Use `live_recitation` for the recitation engine and its feature ownership.
- Do not use legacy names for new code:
  - `ai_recitation`
  - `batch`
  - `semak_bacaan`
  - `upload_audio`
  - old assessment engine names
- Names should describe current responsibility, not historical implementation.
- Quran display components should make display intent clear.
- Quran normalisation services should make comparison intent clear.
- Provider names should match the feature or service they expose.
- Route names should remain stable unless a migration is explicitly required.

## 7. Folder Conventions

- Feature code belongs under `mobile/lib/features/<feature>/`.
- Live Recitation engine code belongs under
  `mobile/lib/features/live_recitation/`.
- Shared UI components belong under `mobile/lib/core/` only when they are reused
  across features.
- Backend application services belong under the existing Laravel module
  structure.
- Tests should mirror the feature or service they protect.
- Engineering standards and process documents belong under `docs/engineering/`.
- Do not create new legacy folders for removed architecture.

## 8. Review Checklist

Before approving a change, verify:

- The change matches the requested scope.
- No Quran source data was modified.
- Live Recitation remains the only recitation engine.
- No duplicate Quran rendering was introduced.
- Matching remains deterministic.
- No fuzzy matching was introduced.
- Normalisation does not alter rendered Quran text.
- Mutalaah, Hafazan, and Murajaah still use the same Live Recitation path where
  applicable.
- UI follows HIFZU Design System.
- Tests cover the changed behaviour.
- Validation commands passed.
- Commit message is accurate.

## 9. Release Checklist

Before release:

- `flutter analyze` passes.
- `flutter test` passes.
- `php artisan test --compact` passes.
- Live Recitation smoke test passes for Mutalaah, Hafazan, and Murajaah.
- Quran display alignment remains valid across all 6,236 ayat.
- No Quran source file has changed.
- Key navigation paths back/home work smoothly.
- Result, retry, and next-ayah flows work.
- Production environment configuration is verified.
- Release notes mention user-visible changes only.

## 10. Regression Checklist

Run regression checks when a change touches Quran rendering, normalisation, or
Live Recitation:

- Muqattaat only expands in valid Quran context.
- Ordinary words such as `أَلَمْ` and `ٱلْمَرْءِ` do not expand into letter
  names.
- Dagger-alef over waw preserves normal waw words such as `أَزْوَٰجٌ`,
  `أَمْوَٰلَهُمْ`, `أَبْوَٰبٍ`, and `وَٰحِدَة`.
- Lexical forms such as `ٱلصَّلَوٰةَ`, `ٱلزَّكَوٰةَ`, and `ٱلْحَيَوٰةَ` match
  modern STT output.
- End-of-ayah waqf forms are accepted where valid.
- Wrong final letters remain rejected.
- Explicit wrong harakat remains detectable when the recognizer supplies
  harakat evidence.
- Repeating earlier words does not cause the engine to mark the rest wrong.
- Live Quran word colours update in real time.
- Pending, current, correct, incorrect, and skipped states remain visually
  distinct.
- Mutalaah, Hafazan, and Murajaah all still run through Live Recitation.
