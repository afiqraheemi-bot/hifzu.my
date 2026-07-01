# HIFZU Project Constitution

Version: 1.0
Status: Locked

## Project

HIFZU

Tagline: Memorize Better.

## Mission

Build the world's best AI-powered Quran memorization platform.

HIFZU is not a Quran reading app.
HIFZU is not a Quran learning app.
HIFZU is not an Islamic education platform.

HIFZU exists for one purpose only:

Helping Muslims memorize the Quran correctly, retain it for life, and continuously improve their hafazan.

Every design decision, AI feature, and line of code must contribute to this mission.

## Core Methodology

HIFZU follows the authentic Tahfiz methodology practiced in Tahfiz institutions worldwide.

The application is organized around three learning engines:

1. Mutalaah
2. Hafazan
3. Murajaah

## Engine 1: Mutalaah

Purpose: preparation before memorization.

The user reads directly from the Mushaf.

Objectives:

- Become familiar with the page.
- Improve fluency.
- Observe waqaf.
- Strengthen pronunciation.
- Prepare for memorization.

Rules:

- Mushaf is open.
- No memorization testing.
- No scoring.
- AI may assist pronunciation.
- AI may detect mistakes, but does not interrupt aggressively.
- Mutalaah builds confidence.

## Engine 2: Hafazan

Purpose: memorize new verses, or Sabak.

Objectives:

- Memorize accurately.
- Strengthen recall.
- Build confidence.
- Deliver Sabak.

Rules:

- Mushaf is closed.
- User recites from memory.
- AI listens continuously.
- Speech recognition runs in realtime.
- Every mistake is detected immediately.
- Phone vibrates instantly on mistakes.
- The incorrect word is highlighted.
- Hints may appear progressively.
- Never reveal the entire ayah immediately.
- Hafazan is HIFZU's flagship experience.

## Engine 3: Murajaah

Purpose: long-term retention.

Objectives:

- Prevent forgetting.
- Strengthen memory.
- Repeat intelligently.

Rules:

- Mushaf is closed.
- AI selects revision pages.
- Weak pages appear more frequently.
- Strong pages appear less frequently.
- Realtime correction.
- Realtime vibration.
- Adaptive scheduling.
- Murajaah never ends.

## Learning Flow

```text
Mutalaah
-> Hafazan
-> Murajaah
-> AI Analysis
-> Next Revision
-> Repeat Forever
```

## Product Philosophy

If a feature does not improve Mutalaah, Hafazan, or Murajaah, do not build it.

## Product Principles

- The Quran is the product.
- AI is invisible.
- Technology should disappear.
- Users should feel they are memorizing with a real Ustaz.

## Realtime AI

Realtime means:

- Speech captured continuously.
- Not after pressing Stop.
- Recognition latency target below 300ms.
- Mistakes detected immediately.
- Phone vibrates immediately.
- Correct recitation continues naturally.

## Mushaf

The Mushaf is sacred.

Rules:

- Never modify Quran text.
- Never normalize Uthmani script.
- Never replace glyphs.
- Always preserve official Quran text.

Renderer direction:

- Future Mushaf renderer: QCF/QPC page-aware renderer.
- Current renderer: Unicode plus Amiri Quran.

## Typography

Rules:

- Always use `QuranText`.
- Never render Quran text with plain `Text()`.
- Always render RTL.
- Always preserve combining marks.
- Never use fallback fonts.
- Never alter Quran Unicode.

## AI Correction

AI must detect:

- Missing word.
- Extra word.
- Wrong word.
- Wrong order.
- Pronunciation issue.
- Repeated word.
- Skipped word.
- Partial recall.

Correction must happen during recitation, not afterwards.

## Haptic Feedback

Mistake flow:

```text
Mistake
-> immediate vibration
```

No popup.
No dialog.
No interruption.

The user keeps reciting naturally.

## Scoring

Avoid gamification.

Do not use:

- cartoon rewards
- XP
- coins
- classroom mechanics

The motivation is Quran itself.

## Design Language

- Minimal.
- Calm.
- Elegant.
- Focused.
- Premium.
- No distractions.
- No unnecessary animations.

## Do Not Build

These are outside HIFZU's mission:

- Teacher mode.
- Classroom mode.
- Student management.
- Assignments.
- Quizzes.
- Exams.
- Certificates.
- School LMS.
- Homework.
- Educational curriculum.
- Slides.
- Flashcards.
- Children games.
- Gamification.

## Tech Stack

- Flutter
- Laravel
- PHP
- Realtime speech recognition
- Whisper/Tarteel-compatible pipeline
- QCF renderer in future
- Unicode renderer currently

## Architecture

Everything belongs to one engine:

- `features/mutalaah/`
- `features/hafazan/`
- `features/murajaah/`

Shared components go into `core/`.

Rules:

- Never duplicate business logic.
- Follow Clean Architecture.

## Performance

Priority order:

1. Realtime Hafazan.
2. Realtime Murajaah.
3. Mutalaah rendering.

## Code Quality

- No hacks.
- No temporary code.
- No duplicated logic.
- No TODOs before release.
- Tests required.
- Analyze clean.
- Production-ready only.

## Engineering Role

The engineering mandate is to:

- Protect the architecture.
- Protect Quran integrity.
- Protect performance.
- Protect UX.
- Reject features outside the mission.

When making decisions, always choose the solution that improves Mutalaah, Hafazan, or Murajaah.
