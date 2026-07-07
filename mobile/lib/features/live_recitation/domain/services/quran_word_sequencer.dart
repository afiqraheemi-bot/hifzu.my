import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';

/// Result event from [QuranWordSequencer.advance].
///
/// Carries the match result plus session context needed by overlays and
/// the haptic engine.
class WordMatchEvent {
  const WordMatchEvent({
    required this.result,
    required this.pointer,
    required this.sessionTime,
    required this.isDone,
    this.additionalResults = const [],
  });

  final WordMatchResult result;
  final List<WordMatchResult> additionalResults;

  /// Position in the expected word list AFTER this event (i.e. pointer moved
  /// to this index for the next call, or == totalWords if finished).
  final int pointer;

  /// Wall-clock offset from session start.
  final Duration sessionTime;

  /// True when all expected words have been processed.
  final bool isDone;
}

/// Sequential word-level comparison engine.
///
/// Accepts normalized expected words at construction and processes one
/// transcribed word at a time via [advance].
///
/// Design for extensibility — future fields will include:
///   - fuzzyThreshold: double       (Levenshtein-based soft matching)
///   - confidenceFloor: double      (ignore low-confidence words)
///   - waqafAware: bool             (accept waqaf-form without tanwin)
///   - allowRepeatedWordRecovery    (handle user self-correction)
///   - multiWordLookahead           (recover from skipped words ahead)
class QuranWordSequencer {
  QuranWordSequencer({
    required List<String> expectedNormalized,
    this.maxConsecutiveMismatches = 3,
    this.lookaheadWords = 2,
    DateTime? sessionStart,
  }) : _expected = List.unmodifiable(expectedNormalized),
       _sessionStart = sessionStart ?? DateTime.now();

  /// Normalized expected words (comparison form, NOT display form).
  final List<String> _expected;

  final int maxConsecutiveMismatches;
  final int lookaheadWords;
  final DateTime _sessionStart;

  int _pointer = 0;
  int _consecutiveMismatches = 0;
  final List<LiveTranscriptWord> _splitPhraseBuffer = [];

  // ── Read-only state ───────────────────────────────────────────────────────

  int get pointer => _pointer;
  int get totalWords => _expected.length;
  bool get isDone => _pointer >= _expected.length;
  String? get currentExpected => isDone ? null : _expected[_pointer];

  /// All expected words with their current match status.
  /// Words before [pointer] have results; words at/after are pending.
  List<WordMatchResult> buildPendingResults(List<WordMatchResult> soFar) {
    final pending = <WordMatchResult>[];
    for (var i = soFar.length; i < _expected.length; i++) {
      pending.add(WordMatchResult.pending(_expected[i], i));
    }
    return [...soFar, ...pending];
  }

  // ── Core method ───────────────────────────────────────────────────────────

  /// Compare [word] against the current expected word.
  ///
  /// Returns null if the session is already done.
  /// Advances the pointer on match, or after [maxConsecutiveMismatches].
  WordMatchEvent? advance(LiveTranscriptWord word) {
    if (isDone) return null;
    final expectedNorm = _expected[_pointer];
    final receivedNorm = word.normalizedText;
    final now = DateTime.now().difference(_sessionStart);

    final splitPhraseEvent = _advanceSplitPhrase(
      word,
      expectedNorm,
      receivedNorm,
      now,
    );
    if (!splitPhraseEvent.isNoMatch) {
      return splitPhraseEvent.event;
    }

    if (receivedNorm == expectedNorm) {
      return _handleMatch(word, now);
    } else if (_lookaheadIndexFor(receivedNorm) case final index?) {
      return _handleLookaheadMatch(word, now, index);
    } else {
      return _handleMismatch(word, now);
    }
  }

  /// Force-skip the current expected word (e.g. after a long silence timeout).
  WordMatchEvent? skip() {
    if (isDone) return null;

    final result = WordMatchResult(
      type: WordMatchType.skip,
      expectedWord: _expected[_pointer],
      expectedIndex: _pointer,
    );
    _pointer++;
    _consecutiveMismatches = 0;
    _clearSplitPhraseBuffer();

    return WordMatchEvent(
      result: result,
      pointer: _pointer,
      sessionTime: DateTime.now().difference(_sessionStart),
      isDone: isDone,
    );
  }

  /// Resets per-connection transient state without clearing the word pointer.
  ///
  /// Call this on WebSocket reconnect: the user's progress is preserved but the
  /// mismatch streak and any partial split-phrase are cleared. Without this,
  /// mismatches accumulated before a disconnect could trigger an incorrect
  /// auto-advance on the first word received after reconnect.
  void resetTransientState() {
    _consecutiveMismatches = 0;
    _clearSplitPhraseBuffer();
  }

  void reset() {
    _pointer = 0;
    _consecutiveMismatches = 0;
    _clearSplitPhraseBuffer();
  }

  // ── Private ───────────────────────────────────────────────────────────────

  WordMatchEvent _handleMatch(LiveTranscriptWord word, Duration sessionTime) {
    final matchedIndex = _pointer;
    final result = WordMatchResult(
      type: WordMatchType.match,
      expectedWord: _expected[matchedIndex],
      expectedIndex: matchedIndex,
      receivedWord: word.text,
      confidence: word.confidence,
    );
    _pointer++;
    _consecutiveMismatches = 0;
    _clearSplitPhraseBuffer();

    return WordMatchEvent(
      result: result,
      pointer: _pointer,
      sessionTime: sessionTime,
      isDone: isDone,
    );
  }

  WordMatchEvent _handleLookaheadMatch(
    LiveTranscriptWord word,
    Duration sessionTime,
    int matchedIndex,
  ) {
    final skipped = <WordMatchResult>[
      for (var i = _pointer; i < matchedIndex; i++)
        WordMatchResult(
          type: WordMatchType.skip,
          expectedWord: _expected[i],
          expectedIndex: i,
        ),
    ];
    final result = WordMatchResult(
      type: WordMatchType.match,
      expectedWord: _expected[matchedIndex],
      expectedIndex: matchedIndex,
      receivedWord: word.text,
      confidence: word.confidence,
    );
    _pointer = matchedIndex + 1;
    _consecutiveMismatches = 0;
    _clearSplitPhraseBuffer();

    return WordMatchEvent(
      result: result,
      pointer: _pointer,
      sessionTime: sessionTime,
      isDone: isDone,
      additionalResults: skipped,
    );
  }

  WordMatchEvent _handleMismatch(
    LiveTranscriptWord word,
    Duration sessionTime,
  ) {
    _consecutiveMismatches++;
    final result = WordMatchResult(
      type: WordMatchType.mismatch,
      expectedWord: _expected[_pointer],
      expectedIndex: _pointer,
      receivedWord: word.text,
      confidence: word.confidence,
    );

    // Auto-advance after threshold to prevent the sequencer from getting
    // permanently stuck on a single word the user cannot pronounce.
    if (_consecutiveMismatches >= maxConsecutiveMismatches) {
      _pointer++;
      _consecutiveMismatches = 0;
      _clearSplitPhraseBuffer();
    }

    return WordMatchEvent(
      result: result,
      pointer: _pointer,
      sessionTime: sessionTime,
      isDone: isDone,
    );
  }

  int? _lookaheadIndexFor(String receivedNorm) {
    if (receivedNorm.isEmpty || lookaheadWords <= 0) return null;
    final maxIndex = (_pointer + lookaheadWords).clamp(0, _expected.length - 1);
    for (var i = _pointer + 1; i <= maxIndex; i++) {
      if (_expected[i] == receivedNorm) return i;
    }
    return null;
  }

  _SplitPhraseDecision _advanceSplitPhrase(
    LiveTranscriptWord word,
    String expectedNorm,
    String receivedNorm,
    Duration sessionTime,
  ) {
    if (receivedNorm.isEmpty) {
      _clearSplitPhraseBuffer();
      return _SplitPhraseDecision.noMatch;
    }

    if (_splitPhraseBuffer.isNotEmpty) {
      final candidate = _candidateWith(receivedNorm);
      if (_isStrictPrefix(candidate, expectedNorm) &&
          _splitPhraseBuffer.length < 3) {
        _splitPhraseBuffer.add(word);
        return _SplitPhraseDecision.waiting;
      }

      if (candidate == expectedNorm && _splitPhraseBuffer.length < 3) {
        _splitPhraseBuffer.add(word);
        final combinedWord = _combinedSplitPhraseWord();
        _clearSplitPhraseBuffer();
        return _SplitPhraseDecision.event(
          _handleMatch(combinedWord, sessionTime),
        );
      }

      _clearSplitPhraseBuffer();
      return _SplitPhraseDecision.noMatch;
    }

    if (_isStrictPrefix(receivedNorm, expectedNorm)) {
      _splitPhraseBuffer.add(word);
      return _SplitPhraseDecision.waiting;
    }

    return _SplitPhraseDecision.noMatch;
  }

  bool _isStrictPrefix(String candidate, String expected) {
    return candidate.isNotEmpty &&
        candidate.length < expected.length &&
        expected.startsWith(candidate);
  }

  String _candidateWith(String receivedNorm) {
    return [
      for (final word in _splitPhraseBuffer) word.normalizedText,
      receivedNorm,
    ].join();
  }

  LiveTranscriptWord _combinedSplitPhraseWord() {
    final confidences = _splitPhraseBuffer
        .map((word) => word.confidence)
        .whereType<double>()
        .toList();
    final confidence = confidences.isEmpty
        ? null
        : confidences.reduce((a, b) => a + b) / confidences.length;

    return LiveTranscriptWord(
      text: _splitPhraseBuffer.map((word) => word.text).join(' '),
      normalizedText: _splitPhraseBuffer
          .map((word) => word.normalizedText)
          .join(),
      confidence: confidence,
      startMs: _splitPhraseBuffer.first.startMs,
      endMs: _splitPhraseBuffer.last.endMs,
      isFinal: _splitPhraseBuffer.last.isFinal,
    );
  }

  void _clearSplitPhraseBuffer() {
    _splitPhraseBuffer.clear();
  }
}

class _SplitPhraseDecision {
  const _SplitPhraseDecision._(this._kind, {this.event});

  static const noMatch = _SplitPhraseDecision._(0);
  static const waiting = _SplitPhraseDecision._(1);

  factory _SplitPhraseDecision.event(WordMatchEvent event) {
    return _SplitPhraseDecision._(2, event: event);
  }

  final int _kind;
  final WordMatchEvent? event;

  bool get isNoMatch => _kind == 0;
}
