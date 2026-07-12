# Sprint Alpha Real-World Recitation Validation

Date: 2026-07-12

## Scope

This sprint expands internal validation coverage for the current production
Live Recitation engine. It does not add features, redesign UI, loosen matching,
or change Quran source data.

Live Recitation remains the single recitation engine.

## Coverage Report

Automated suite:

- `mobile/test/features/live_recitation/real_world_recitation_validation_test.dart`

Corpus source:

- `database/seeders/data/quran.json`

Covered ayat:

- Al-Fatihah: 7 ayat
- Al-Ikhlas: 4 ayat
- Al-Kafirun: 6 ayat
- Al-Kawthar: 3 ayat
- Al-Falaq: 5 ayat
- An-Nas: 6 ayat
- Opening of Al-Baqarah: ayat 1-5
- Ayatul Kursi: Al-Baqarah 2:255
- Longest ayah: Al-Baqarah 2:282
- Similar-word ayat: Al-Mulk 67:3-4

Total coverage:

- 40 Quran ayat
- 10 real-world scenario groups
- 400 scenario checks

Validated scenarios for every covered ayah:

- Correct recitation
- Wrong word
- Missing word
- Extra word
- Repeated word
- Pause
- Restart
- Slow speech
- Fast speech
- Reconnect mid-ayah

## False Positive Candidates

No new false positive candidates were found in the automated deterministic
suite.

The extra-word scenario rejects injected words and then recovers on the next
correct Quran word.

The wrong-word scenario keeps the ayah incomplete and marks the current word as
incorrect.

## False Negative Candidates

No new false negative candidates were found in the automated deterministic
suite.

The missing-word scenario either:

- marks a normal omitted word as skipped through deterministic lookahead, or
- blocks safely for non-skippable muqattaat tokens.

## High-Risk Words And Patterns

The suite intentionally covers these risk areas:

- Muqattaat: Al-Baqarah 2:1.
- Short repeated openings: `قُلْ` in Al-Ikhlas, Al-Kafirun, Al-Falaq, and
  An-Nas.
- Similar repeated phrase structures: Al-Mulk 67:3-4.
- Long ayah sequencing and recovery: Al-Baqarah 2:282.
- High-density theological vocabulary: Ayatul Kursi.
- Waqf-sensitive short endings: Al-Kawthar.
- Repeated user self-correction and restart behaviour.
- Reconnect/transient reset behaviour mid-ayah.

## Deterministic Normalization Improvements

No deterministic normalization improvement was required by this sprint.

No fuzzy matching was added.

No matching rule was globally loosened.

No Quran source data was modified.

## Validation Commands

Required validation:

```bash
flutter analyze
flutter test
php artisan test
```
