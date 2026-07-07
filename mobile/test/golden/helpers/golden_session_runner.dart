import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_word_sequencer.dart';
import 'transcript_fixture.dart';

/// Runs a [TranscriptFixture] through the normalizer + sequencer and asserts
/// the produced match types equal [fixture.expectedMatchTypes].
///
/// This is the core of the golden regression suite: given a known Deepgram
/// transcript, verify the engine produces the expected word-level results.
void runGoldenFixture(TranscriptFixture fixture) {
  final expectedNorm = QuranArabicNormalizer.tokenize(fixture.targetText);

  expect(
    fixture.expectedMatchTypes.length,
    expectedNorm.length,
    reason:
        '${fixture.ayahRef}: expectedMatchTypes length (${fixture.expectedMatchTypes.length}) '
        'must match tokenized word count (${expectedNorm.length})',
  );

  final sequencer = QuranWordSequencer(expectedNormalized: expectedNorm);
  // resultsByIndex[i] holds the match type for the i-th expected word.
  final resultsByIndex = List<WordMatchType?>.filled(expectedNorm.length, null);

  for (final tw in fixture.transcriptWords) {
    final normalized = QuranArabicNormalizer.normalizeForComparison(tw.word);
    if (normalized.isEmpty) continue;

    final word = LiveTranscriptWord(
      text: tw.word,
      normalizedText: normalized,
      confidence: tw.confidence,
      startMs: tw.start != null ? (tw.start! * 1000).round() : null,
      endMs: tw.end != null ? (tw.end! * 1000).round() : null,
      isFinal: tw.isFinal,
    );

    final event = sequencer.advance(word);
    if (event == null) continue;

    for (final r in event.additionalResults) {
      if (r.expectedIndex >= 0 && r.expectedIndex < resultsByIndex.length) {
        resultsByIndex[r.expectedIndex] = r.type;
      }
    }
    if (event.result.expectedIndex >= 0 &&
        event.result.expectedIndex < resultsByIndex.length) {
      resultsByIndex[event.result.expectedIndex] = event.result.type;
    }
  }

  for (var i = 0; i < expectedNorm.length; i++) {
    final actual = resultsByIndex[i] ?? WordMatchType.pending;
    expect(
      actual,
      fixture.expectedMatchTypes[i],
      reason:
          '${fixture.ayahRef} word $i (${expectedNorm[i]}): '
          'expected ${fixture.expectedMatchTypes[i]}, got $actual',
    );
  }
}
