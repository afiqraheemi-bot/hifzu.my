# HIFZU V1 Release Guardrails

Status: Release guardrail

## 1. Live Recitation Mode

Live Recitation Mode is deferred to V2.

V1 must not attempt Tarteel-style live recitation, live word-by-word scoring,
streaming STT, or hidden-text live Murajaah reveal. These remain research and
prototype work until after the V1 release is stable.

## 2. Current V1 Scope

V1 is focused on the core memorization experience:

- Batch Semak Bacaan
- Hafazan
- Murajaah AI
- Quran Browser
- Design System V2

## 3. Frozen Areas

Do not modify these areas during V1 release hardening unless there is an
approved critical bug fix:

- AI engine
- Deepgram batch provider
- Scoring engine
- Tokenizer
- Alignment

## 4. Allowed V1 Changes

Allowed V1 work should support release readiness only:

- Release readiness
- Privacy and consent
- UX polish
- Bug fixes
- App Store readiness

## 5. V2 Research Backlog

The following items are explicitly deferred to V2 research:

- Deepgram streaming prototype
- Live alignment service
- Quran word segmentation
- Latency and cost study
