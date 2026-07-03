import 'package:flutter/foundation.dart';

/// The outcome of comparing one received word against one expected word.
enum WordMatchType {
  /// Received word matches the expected word (after normalization).
  match,

  /// Received word does not match the expected word.
  mismatch,

  /// Expected word was never received — sequencer auto-advanced past it.
  skip,

  /// Word has not yet been assessed (initial state for pending words).
  pending,
}

/// The result of a single word-level comparison from [QuranWordSequencer].
///
/// Designed for extensibility — future versions will carry:
///   - pronunciation confidence score
///   - fuzzy match distance
///   - waqaf assessment
///   - tajwid notes
@immutable
class WordMatchResult {
  const WordMatchResult({
    required this.type,
    required this.expectedWord,
    required this.expectedIndex,
    this.receivedWord,
    this.confidence,
  });

  final WordMatchType type;

  /// The expected Uthmani word (original text — NEVER modified).
  final String expectedWord;

  /// Zero-based position in the target word list.
  final int expectedIndex;

  /// The raw transcribed word (null if skipped — never received).
  final String? receivedWord;

  /// STT confidence score for the received word (0.0–1.0, null if unavailable).
  final double? confidence;

  bool get isCorrect => type == WordMatchType.match;
  bool get isMistake =>
      type == WordMatchType.mismatch || type == WordMatchType.skip;
  bool get isPending => type == WordMatchType.pending;

  static WordMatchResult pending(String expectedWord, int expectedIndex) {
    return WordMatchResult(
      type: WordMatchType.pending,
      expectedWord: expectedWord,
      expectedIndex: expectedIndex,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordMatchResult &&
          type == other.type &&
          expectedWord == other.expectedWord &&
          expectedIndex == other.expectedIndex &&
          receivedWord == other.receivedWord &&
          confidence == other.confidence;

  @override
  int get hashCode =>
      Object.hash(type, expectedWord, expectedIndex, receivedWord, confidence);

  @override
  String toString() =>
      'WordMatchResult(type: $type, expected: "$expectedWord", '
      'received: "$receivedWord", index: $expectedIndex)';
}
