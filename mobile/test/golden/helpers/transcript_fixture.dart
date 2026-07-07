import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';

/// One word as Deepgram returns it in the `words` array of a transcript event.
class TranscriptWord {
  const TranscriptWord({
    required this.word,
    this.start,
    this.end,
    this.confidence = 0.95,
    this.isFinal = true,
  });

  final String word;
  final double? start;
  final double? end;
  final double confidence;
  final bool isFinal;
}

/// A golden fixture capturing the expected sequencer output for a known
/// Deepgram transcript of a specific Quran ayah.
///
/// ## Purpose
/// These fixtures let us regression-test the full normalizer → sequencer
/// pipeline without audio files. The [transcriptWords] simulate what
/// Deepgram Nova-3 returns for a correct recitation of [targetText].
///
/// ## Adding real recordings
/// When real audio recordings are available:
/// 1. Record the ayah and send it through Deepgram.
/// 2. Copy the returned `words` array into [transcriptWords].
/// 3. Set [expectedMatchTypes] to the expected engine output.
/// 4. Confirm the test passes.
class TranscriptFixture {
  const TranscriptFixture({
    required this.ayahRef,
    required this.targetText,
    required this.transcriptWords,
    required this.expectedMatchTypes,
  });

  /// Human-readable ayah reference, e.g. '112:1'.
  final String ayahRef;

  /// Original Uthmani text of the ayah (never modified — display use only).
  final String targetText;

  /// Simulated Deepgram transcript words in arrival order.
  final List<TranscriptWord> transcriptWords;

  /// Expected [WordMatchType] per target word, indexed by word position.
  final List<WordMatchType> expectedMatchTypes;
}
