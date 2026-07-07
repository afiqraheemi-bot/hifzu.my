import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import '../helpers/transcript_fixture.dart';

// ── Al-Ikhlas (112) ───────────────────────────────────────────────────────────

/// 112:1 — perfect recitation. Deepgram Nova-3 Arabic output for:
/// قُلْ هُوَ ٱللَّهُ أَحَدٌ
const alIkhlasAyah1Perfect = TranscriptFixture(
  ayahRef: '112:1',
  targetText: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
  transcriptWords: [
    TranscriptWord(word: 'قل', start: 0.10, end: 0.40),
    TranscriptWord(word: 'هو', start: 0.50, end: 0.80),
    TranscriptWord(word: 'الله', start: 0.90, end: 1.30),
    TranscriptWord(word: 'احد', start: 1.40, end: 1.90),
  ],
  expectedMatchTypes: [
    WordMatchType.match,
    WordMatchType.match,
    WordMatchType.match,
    WordMatchType.match,
  ],
);

/// 112:1 — one word skipped (هو omitted from transcript).
const alIkhlasAyah1Skipped = TranscriptFixture(
  ayahRef: '112:1 (هو skipped)',
  targetText: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
  transcriptWords: [
    TranscriptWord(word: 'قل', start: 0.10, end: 0.40),
    TranscriptWord(word: 'الله', start: 0.50, end: 0.90), // هو omitted
    TranscriptWord(word: 'احد', start: 1.00, end: 1.50),
  ],
  expectedMatchTypes: [
    WordMatchType.match,
    WordMatchType.skip,    // هو was never said
    WordMatchType.match,
    WordMatchType.match,
  ],
);

// ── Al-Fatihah (1) ────────────────────────────────────────────────────────────

/// 1:1 — Basmala, perfect recitation. Alef-wasla (ٱ) normalizes to ا.
const alFatihahBasmala = TranscriptFixture(
  ayahRef: '1:1',
  targetText: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
  transcriptWords: [
    TranscriptWord(word: 'بسم', start: 0.10, end: 0.50),
    TranscriptWord(word: 'الله', start: 0.60, end: 1.00),
    TranscriptWord(word: 'الرحمان', start: 1.10, end: 1.70),
    TranscriptWord(word: 'الرحيم', start: 1.80, end: 2.40),
  ],
  expectedMatchTypes: [
    WordMatchType.match,
    WordMatchType.match,
    WordMatchType.match,
    WordMatchType.match,
  ],
);

// ── Al-Kafirun (109) — split-phrase verification ──────────────────────────────

/// 109:1 — يَـٰٓأَيُّهَا split into two tokens by Deepgram (يا + ايها).
const alKafirunAyah1SplitPhrase = TranscriptFixture(
  ayahRef: '109:1',
  targetText: 'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ',
  transcriptWords: [
    TranscriptWord(word: 'قل', start: 0.10, end: 0.40),
    TranscriptWord(word: 'يا', start: 0.50, end: 0.70),   // split part 1
    TranscriptWord(word: 'ايها', start: 0.70, end: 1.00), // split part 2
    TranscriptWord(word: 'الكافرون', start: 1.10, end: 1.80),
  ],
  expectedMatchTypes: [
    WordMatchType.match,
    WordMatchType.match, // يَـٰٓأَيُّهَا matched as split phrase
    WordMatchType.match,
  ],
);
