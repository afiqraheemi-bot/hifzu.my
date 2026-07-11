import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';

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
    this.matchSource = 'exact',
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
  final String matchSource;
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
    List<String>? expectedDisplay,
    Set<int>? terminalWordIndexes,
    this.maxConsecutiveMismatches = 3,
    this.lookaheadWords = 2,
    this.lookbehindWords = 48,
    this.vowelConfidenceFloor = 0.82,
    Set<int>? nonSkippableIndexes,
    DateTime? sessionStart,
  }) : _expected = List.unmodifiable(expectedNormalized),
       _nonSkippableIndexes = Set.unmodifiable(nonSkippableIndexes ?? const {}),
       _terminalWordIndexes = Set.unmodifiable(
         terminalWordIndexes ??
             (expectedNormalized.isEmpty
                 ? const <int>{}
                 : {expectedNormalized.length - 1}),
       ),
       _expectedDisplay = List.unmodifiable(
         expectedDisplay != null &&
                 expectedDisplay.length == expectedNormalized.length
             ? expectedDisplay
             : expectedNormalized,
       ),
       _sessionStart = sessionStart ?? DateTime.now();

  /// Normalized expected words (comparison form, NOT display form).
  final List<String> _expected;
  final List<String> _expectedDisplay;
  final Set<int> _nonSkippableIndexes;
  final Set<int> _terminalWordIndexes;

  final int maxConsecutiveMismatches;
  final int lookaheadWords;
  final int lookbehindWords;
  final double vowelConfidenceFloor;
  static const int _immediateLookbehindWords = 8;
  final DateTime _sessionStart;

  int _pointer = 0;
  int _consecutiveMismatches = 0;
  final List<LiveTranscriptWord> _splitPhraseBuffer = [];

  // ── Read-only state ───────────────────────────────────────────────────────

  int get pointer => _pointer;
  int get totalWords => _expected.length;
  bool get isDone => _pointer >= _expected.length;
  String? get currentExpected => isDone ? null : _expected[_pointer];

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
      if (_hasExplicitHarakatConflict(word, _pointer)) {
        return _handleMismatch(word, now, matchSource: 'harakat');
      }
      if (_hasWeakVowelEvidence(word, _pointer)) {
        return _handleMismatch(word, now, matchSource: 'harakat_uncertain');
      }
      return _handleMatch(word, now);
    } else if (_isTerminalWaqfMatch(receivedNorm, expectedNorm)) {
      if (_hasExplicitHarakatConflict(word, _pointer)) {
        return _handleMismatch(word, now, matchSource: 'harakat');
      }
      return _handleMatch(word, now, matchSource: 'terminal_waqf');
    } else if (_lookbehindIndexFor(receivedNorm) case final index?) {
      if (_hasExplicitHarakatConflict(word, index)) {
        return _handleMismatch(word, now, matchSource: 'harakat');
      }
      return _handleLookbehindRepeat(word, now, index);
    } else if (_lookaheadIndexFor(receivedNorm) case final index?) {
      if (_hasExplicitHarakatConflict(word, index)) {
        return _handleMismatch(word, now, matchSource: 'harakat');
      }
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

  WordMatchEvent _handleMatch(
    LiveTranscriptWord word,
    Duration sessionTime, {
    String matchSource = 'exact',
  }) {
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
      matchSource: matchSource,
    );
  }

  WordMatchEvent _handleLookaheadMatch(
    LiveTranscriptWord word,
    Duration sessionTime,
    int matchedIndex,
  ) {
    if (_hasNonSkippableGap(matchedIndex)) {
      return _handleMismatch(word, sessionTime);
    }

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
      matchSource: 'lookahead',
    );
  }

  WordMatchEvent _handleLookbehindRepeat(
    LiveTranscriptWord word,
    Duration sessionTime,
    int repeatedIndex,
  ) {
    final result = WordMatchResult(
      type: WordMatchType.match,
      expectedWord: _expected[repeatedIndex],
      expectedIndex: repeatedIndex,
      receivedWord: word.text,
      confidence: word.confidence,
    );
    final resetToPending = <WordMatchResult>[
      for (var i = repeatedIndex + 1; i < _expected.length; i++)
        WordMatchResult.pending(_expected[i], i),
    ];
    _pointer = repeatedIndex + 1;
    _consecutiveMismatches = 0;
    _clearSplitPhraseBuffer();

    return WordMatchEvent(
      result: result,
      pointer: _pointer,
      sessionTime: sessionTime,
      isDone: isDone,
      additionalResults: resetToPending,
      matchSource: 'lookbehind_repeat',
    );
  }

  WordMatchEvent _handleMismatch(
    LiveTranscriptWord word,
    Duration sessionTime, {
    String matchSource = 'mismatch',
  }) {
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
    if (_consecutiveMismatches >= maxConsecutiveMismatches &&
        !_nonSkippableIndexes.contains(_pointer)) {
      _pointer++;
      _consecutiveMismatches = 0;
      _clearSplitPhraseBuffer();
    }

    return WordMatchEvent(
      result: result,
      pointer: _pointer,
      sessionTime: sessionTime,
      isDone: isDone,
      matchSource: matchSource,
    );
  }

  bool _hasExplicitHarakatConflict(LiveTranscriptWord word, int expectedIndex) {
    if (!QuranArabicNormalizer.hasExplicitHarakat(word.text)) return false;
    if (expectedIndex < 0 || expectedIndex >= _expectedDisplay.length) {
      return false;
    }

    final expected = _expectedDisplay[expectedIndex];
    if (!QuranArabicNormalizer.hasExplicitHarakat(expected)) return false;
    if (QuranArabicNormalizer.normalizeForComparison(expected) !=
        word.normalizedText) {
      return false;
    }

    return QuranArabicNormalizer.harakatSignature(expected) !=
        QuranArabicNormalizer.harakatSignature(word.text);
  }

  bool _hasNonSkippableGap(int matchedIndex) {
    for (var i = _pointer; i < matchedIndex; i++) {
      if (_nonSkippableIndexes.contains(i)) return true;
    }
    return false;
  }

  bool _hasWeakVowelEvidence(LiveTranscriptWord word, int expectedIndex) {
    if (QuranArabicNormalizer.hasExplicitHarakat(word.text)) return false;
    final confidence = word.confidence;
    if (confidence == null || confidence >= vowelConfidenceFloor) return false;
    if (expectedIndex < 0 || expectedIndex >= _expectedDisplay.length) {
      return false;
    }

    final expected = _expectedDisplay[expectedIndex];
    return QuranArabicNormalizer.isVowelSensitiveDisplayWord(expected) &&
        QuranArabicNormalizer.normalizeForComparison(expected) ==
            word.normalizedText;
  }

  int? _lookaheadIndexFor(String receivedNorm) {
    if (receivedNorm.isEmpty || lookaheadWords <= 0) return null;
    final maxIndex = (_pointer + lookaheadWords).clamp(0, _expected.length - 1);
    for (var i = _pointer + 1; i <= maxIndex; i++) {
      if (_expected[i] == receivedNorm) return i;
    }
    return null;
  }

  int? _lookbehindIndexFor(String receivedNorm) {
    if (receivedNorm.isEmpty || lookbehindWords <= 0 || _pointer == 0) {
      return null;
    }
    if (_pointer > lookbehindWords &&
        _expected.first == receivedNorm &&
        _isSafeDeepRepeatAnchor(receivedNorm)) {
      return 0;
    }
    final immediateMinIndex = (_pointer - _immediateLookbehindWords).clamp(
      0,
      _expected.length - 1,
    );
    for (var i = _pointer - 1; i >= immediateMinIndex; i--) {
      if (_expected[i] == receivedNorm) return i;
    }

    final minIndex = (_pointer - lookbehindWords).clamp(
      0,
      _expected.length - 1,
    );
    for (var i = immediateMinIndex - 1; i >= minIndex; i--) {
      if (_expected[i] == receivedNorm &&
          _isSafeDeepRepeatAnchor(receivedNorm)) {
        return i;
      }
    }
    return null;
  }

  bool _isSafeDeepRepeatAnchor(String receivedNorm) {
    return receivedNorm.length >= 4;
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

      if (candidate == expectedNorm) {
        _splitPhraseBuffer.add(word);
        final combinedWord = _combinedSplitPhraseWord();
        _clearSplitPhraseBuffer();
        return _SplitPhraseDecision.event(
          _handleMatch(combinedWord, sessionTime, matchSource: 'split_phrase'),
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

  bool _isTerminalWaqfMatch(String received, String expected) {
    if (!_terminalWordIndexes.contains(_pointer)) return false;

    for (final form in _terminalWaqfForms(expected)) {
      if (received == form) return true;
      if (_isTerminalVowelArtifact(received, form)) return true;
    }
    return false;
  }

  Set<String> _terminalWaqfForms(String expected) {
    final forms = <String>{expected};
    if (expected.startsWith('ال') && expected.length > 2) {
      final bareExpected = expected.substring(2);
      forms
        ..add(bareExpected)
        ..add('ل$bareExpected');
    }
    return forms;
  }

  bool _isTerminalVowelArtifact(String received, String expected) {
    if (expected.length < 4 || expected.endsWith('ا')) return false;
    return received == '$expectedا' || received == '$expectedه';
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
