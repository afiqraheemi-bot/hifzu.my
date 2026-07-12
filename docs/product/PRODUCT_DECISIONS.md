# HIFZU Product Decisions

Status: Accepted

Date: 2026-07-12

This document records major product decisions that define the current HIFZU
product direction. It describes the product as it is currently being built and
released.

## 1. HIFZU Is The Tahfiz Platform

HIFZU is the Tahfiz Platform.

The product exists to help Muslims memorize the Quran correctly, retain it, and
improve their hafazan through Mutalaah, Hafazan, and Murajaah.

HIFZU is not a general Quran reader, generic Islamic education app, or broad
content platform.

## 2. Murajaah Is A Future Standalone Product

Murajaah is part of HIFZU today and remains integrated into the current learning
flow.

As a product decision, Murajaah may become a standalone product in the future.
This does not change the current release architecture. Current implementation
continues to share the HIFZU Quran source, Live Recitation engine, design
system, and validation standards.

## 3. Live Recitation Is The Only Recitation Engine

Live Recitation is the single recitation engine for Mutalaah, Hafazan, and
Murajaah.

All correction, progress display, retry, result, and next-ayah behaviour must
come from Live Recitation session state.

## 4. Quran Source Must Never Be Modified

The Quran source is sacred production data.

Feature work, matching work, UI work, and scoring work must not modify Quran
source text. Corrections happen through rendering, normalisation, comparison, or
runtime logic while preserving the canonical Quran data.

## 5. Deterministic Matching Only

HIFZU matching must be deterministic and explainable.

The system may add narrow, tested normalisation rules for known Quran/STT
orthographic differences. It must not use fuzzy matching or broad acceptance
rules that hide recitation mistakes.

## 6. Accuracy Before Tajwid

The immediate product priority is accurate recitation matching.

Before advanced Tajwid scoring, HIFZU must be strong at:

- correct word detection
- wrong word detection
- missing word detection
- extra word detection
- repeated word handling
- restart and pause handling
- valid waqf handling
- Quran/STT orthographic normalisation

Tajwid can build on top of a stable matching foundation later.

## 7. Release First, Modularize Later

The current priority is release stability.

Large modularization is deferred until after release unless required to remove
legacy architecture safely. Current work should prefer scoped fixes, regression
tests, and documentation over broad restructuring.

## 8. One Quran

HIFZU uses one Quran source of truth.

Rendered Quran text, matching targets, tests, and Quran-aware flows must derive
from the canonical Quran dataset.

## 9. One Engine

HIFZU uses one recitation engine.

Mutalaah, Hafazan, and Murajaah may present different learning experiences, but
the underlying recitation runtime is Live Recitation.

## 10. One Truth

HIFZU product and engineering decisions must preserve one truth across the
system:

- one canonical Quran source
- one Live Recitation engine
- one deterministic matching standard
- one HIFZU design system
- one validation expectation before release

When there is a conflict, Quran correctness and recitation accuracy come first.
