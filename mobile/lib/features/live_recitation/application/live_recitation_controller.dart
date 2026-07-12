import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_haptics.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_metrics.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_stt_session_manager.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_word_sequencer.dart';

/// Orchestrates the full realtime recitation pipeline:
///
///   Backend credential → Deepgram WebSocket → SpeechAudioStreamer
///   → QuranWordSequencer → LiveRecitationSession state
///
/// Consumer widgets observe [state] and rebuild on each update.
class LiveRecitationController extends Notifier<LiveRecitationSession> {
  // ── Collaborators ─────────────────────────────────────────────────────────

  late LiveSttSessionManager _sttSessionManager;
  late LiveRecitationHaptics _haptics;

  // ── Internal state ────────────────────────────────────────────────────────

  LiveSttSessionHandle? _sttHandle;
  StreamSubscription<dynamic>? _wsSub;
  QuranWordSequencer? _sequencer;
  List<WordMatchResult> _matchResults = [];
  List<String> _expectedWords = [];
  final _metrics = LiveRecitationMetrics();
  final _processedProviderWordKeys = <String>{};
  int _lastProcessedWordEndMs = -1;
  int _sessionGeneration = 0;
  int _connectionGeneration = 0;
  int _activeConnectionGeneration = 0;

  // ── Reconnect state ───────────────────────────────────────────────────────

  int _reconnectAttempts = 0;
  static const _maxReconnects = 3;
  static const _completedCleanupWaitTimeout = Duration(milliseconds: 750);
  Timer? _reconnectTimer;
  Future<void>? _cleanupInFlight;
  Future<void>? _completedCleanupInFlight;

  @override
  LiveRecitationSession build() {
    _sttSessionManager = ref.read(liveSttSessionManagerProvider);
    _haptics = ref.read(liveRecitationHapticsProvider);

    ref.onDispose(() {
      _reconnectTimer?.cancel();
      unawaited(_runCleanup());
    });

    return const LiveRecitationSession();
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Begin a live session for the given target text.
  ///
  /// [targetText] is the concatenated Uthmani text to recite.
  /// The text is tokenized and normalized internally; the original
  /// Uthmani display words are preserved separately for the UI.
  Future<void> start(
    String targetText, {
    LiveRecitationMode mode = LiveRecitationMode.hafazan,
    int? surahNumber,
    int? ayahNumber,
  }) async {
    final sessionGeneration = ++_sessionGeneration;
    _debugLog(
      'start requested',
      sessionGeneration: sessionGeneration,
      mode: mode,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
    state = const LiveRecitationSession(
      status: LiveRecitationStatus.connecting,
    );

    try {
      await _prepareForNewSession();
      if (sessionGeneration != _sessionGeneration) return;

      _reset();
      _reconnectAttempts = 0;
      _expectedWords = QuranArabicNormalizer.tokenize(
        targetText,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      );
      final expectedDisplayWords = QuranArabicNormalizer.displayTokens(
        targetText,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      );
      final terminalWordIndexes = _terminalWordIndexesFor(
        targetText,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      );
      final nonSkippableIndexes = QuranArabicNormalizer.muqattaatTokenIndexes(
        targetText,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      );
      final tuning = _LiveRecitationTuning.forMode(mode);

      _sequencer = QuranWordSequencer(
        expectedNormalized: _expectedWords,
        expectedDisplay: expectedDisplayWords,
        terminalWordIndexes: terminalWordIndexes,
        nonSkippableIndexes: nonSkippableIndexes,
        maxConsecutiveMismatches: tuning.maxConsecutiveMismatches,
        lookaheadWords: tuning.lookaheadWords,
        lookbehindWords: tuning.lookbehindWords,
        vowelConfidenceFloor: tuning.vowelConfidenceFloor,
        sessionStart: DateTime.now(),
      );

      _matchResults = List.generate(
        _expectedWords.length,
        (i) => WordMatchResult.pending(_expectedWords[i], i),
      );

      state = LiveRecitationSession(
        status: LiveRecitationStatus.connecting,
        wordPointer: 0,
        matchResults: List.unmodifiable(_matchResults),
        connectedAt: DateTime.now(),
      );
    } catch (error, stack) {
      if (sessionGeneration != _sessionGeneration) return;
      if (kDebugMode) {
        debugPrint('LiveRecitation start setup failed: $error\n$stack');
      }
      state = LiveRecitationSession(
        status: LiveRecitationStatus.error,
        errorMessage: 'Tidak dapat memulakan sesi langsung. Sila cuba semula.',
        completedAt: DateTime.now(),
      );
      return;
    }

    await _openConnection(sessionGeneration);
  }

  /// Restart the current live session with the same target.
  ///
  /// Used by the result screen retry action. It waits for any previous
  /// microphone/WebSocket cleanup to finish before opening a fresh stream.
  Future<void> restart(
    String targetText, {
    LiveRecitationMode mode = LiveRecitationMode.hafazan,
    int? surahNumber,
    int? ayahNumber,
  }) async {
    _debugLog(
      'retry started',
      sessionGeneration: _sessionGeneration + 1,
      mode: mode,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
    _reconnectTimer?.cancel();
    _sessionGeneration++;
    final wasActive = state.isActive;
    if (wasActive) {
      await _runCleanup();
    } else {
      await _waitForCompletedCleanup();
      if (_sttHandle != null || _wsSub != null) {
        await _cleanup();
      } else {
        _invalidateActiveConnection();
      }
    }
    state = state.copyWith(status: LiveRecitationStatus.idle);
    await start(
      targetText,
      mode: mode,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
  }

  /// Stop the session manually (called on page dispose / navigation back).
  Future<void> stop({bool complete = true}) async {
    if (!state.isActive) return;
    _debugLog('close requested', sessionGeneration: _sessionGeneration);
    _sessionGeneration++;
    _reconnectTimer?.cancel();
    _invalidateActiveConnection();
    if (complete) {
      state = state.copyWith(
        status: LiveRecitationStatus.completed,
        completedAt: DateTime.now(),
      );
    }
    await _runCleanup();
  }

  // ── Connection ────────────────────────────────────────────────────────────

  Future<void> _openConnection(int sessionGeneration) async {
    _metrics.recordConnectStart();

    try {
      final connectionGeneration = ++_connectionGeneration;
      _activeConnectionGeneration = connectionGeneration;
      final handle = await _sttSessionManager.open(onAudioError: _onAudioError);
      if (sessionGeneration != _sessionGeneration || !state.isActive) {
        await _sttSessionManager.close(handle);
        return;
      }
      _sttHandle = handle;
      _sttSessionManager.startKeepAlive(handle);
      _metrics.recordConnected();

      state = state.copyWith(
        status: LiveRecitationStatus.listening,
        connectedAt: DateTime.now(),
      );
      _debugLog(
        'listening entered',
        sessionGeneration: sessionGeneration,
        connectionGeneration: connectionGeneration,
      );

      _wsSub = _sttHandle!.stream.listen(
        (raw) => _onWsMessage(raw, connectionGeneration),
        onError: (Object error, StackTrace stack) =>
            _onWsError(error, stack, connectionGeneration),
        onDone: () => _onWsDone(connectionGeneration),
        cancelOnError: false,
      );
    } on LiveRecitationStartException catch (e) {
      // Permanent failure (e.g. expired credential) — do not retry.
      await _runCleanup();
      state = state.copyWith(
        status: LiveRecitationStatus.error,
        errorMessage: e.message,
        completedAt: DateTime.now(),
      );
    } catch (e) {
      _scheduleReconnect(isInitial: true, error: e);
    }
  }

  // ── Reconnect ─────────────────────────────────────────────────────────────

  void _scheduleReconnect({bool isInitial = false, Object? error}) {
    if (!isInitial) _metrics.recordDisconnect();

    if (_reconnectAttempts >= _maxReconnects) {
      unawaited(_runCleanup());
      state = state.copyWith(
        status: LiveRecitationStatus.error,
        errorMessage: 'Sambungan terputus. Sila cuba semula.',
        completedAt: DateTime.now(),
      );
      return;
    }

    _reconnectAttempts++;
    state = state.copyWith(status: LiveRecitationStatus.reconnecting);

    // Exponential backoff: 1s, 2s, 4s
    final delay = Duration(
      milliseconds: 1000 * (1 << (_reconnectAttempts - 1)),
    );
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, _doReconnect);
  }

  Future<void> _doReconnect() async {
    if (!state.isReconnecting) return;

    // Tear down old connection without transitioning state.
    await _wsSub?.cancel();
    _wsSub = null;
    await _sttSessionManager.close(_sttHandle);
    _sttHandle = null;
    _lastProcessedWordEndMs = -1;
    _processedProviderWordKeys.clear();
    _sequencer?.resetTransientState();

    // Reconnect preserving pointer and match results; transient state is reset
    // above so accumulated mismatches do not carry over to the new connection.
    await _openConnection(_sessionGeneration);
  }

  // ── WebSocket events ─────────────────────────────────────────────────────

  void _onWsMessage(dynamic raw, int connectionGeneration) {
    if (connectionGeneration != _activeConnectionGeneration) return;
    if (raw is! String) return;

    final Map<String, dynamic> payload;
    try {
      payload = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final results = payload['channel']?['alternatives'] as List?;
    if (results == null || results.isEmpty) {
      return;
    }

    if (results.first is! Map<String, dynamic>) return;
    final alternative = results.first as Map<String, dynamic>;
    final isFinal = payload['is_final'] as bool? ?? false;
    final words = alternative['words'] as List? ?? [];
    final transcript = (alternative['transcript'] as String? ?? '').trim();

    var processedWords = 0;
    for (final wordData in words) {
      if (wordData is! Map<String, dynamic>) continue;
      final word = _wordFromDeepgram(wordData, isFinal: isFinal);
      if (word == null || _hasProcessedProviderWord(word)) continue;
      _markProviderWordProcessed(word);
      _processWord(word);
      processedWords++;
    }

    if (!isFinal) {
      state = state.copyWith(
        transcript: state.transcript.withInterim(transcript),
      );
    } else if (processedWords == 0) {
      state = state.copyWith(transcript: state.transcript.clearInterim());
    }
  }

  LiveTranscriptWord? _wordFromDeepgram(
    Map<String, dynamic> wordData, {
    required bool isFinal,
  }) {
    final rawWord = (wordData['word'] as String? ?? '').trim();
    if (rawWord.isEmpty) return null;

    final normalized = QuranArabicNormalizer.normalizeForComparison(rawWord);
    if (normalized.isEmpty) return null;

    return LiveTranscriptWord(
      text: rawWord,
      normalizedText: normalized,
      confidence: (wordData['confidence'] as num?)?.toDouble(),
      startMs: _secondsToMilliseconds(wordData['start']),
      endMs: _secondsToMilliseconds(wordData['end']),
      isFinal: isFinal,
    );
  }

  bool _hasProcessedProviderWord(LiveTranscriptWord word) {
    // Key check must come first: words with null timestamps share the key
    // '-1:-1:<text>' and must be deduped by the set, not by the timestamp fence.
    if (_processedProviderWordKeys.contains(_providerWordKey(word))) {
      return true;
    }
    final endMs = word.endMs;
    if (endMs == null) return false;
    return endMs < _lastProcessedWordEndMs;
  }

  void _markProviderWordProcessed(LiveTranscriptWord word) {
    _processedProviderWordKeys.add(_providerWordKey(word));
    final endMs = word.endMs;
    if (endMs == null) return;
    if (endMs > _lastProcessedWordEndMs) {
      _lastProcessedWordEndMs = endMs;
    }
  }

  String _providerWordKey(LiveTranscriptWord word) {
    return '${word.startMs ?? -1}:${word.endMs ?? -1}:${word.normalizedText}';
  }

  void _processWord(LiveTranscriptWord word) {
    final event = _sequencer?.advance(word);
    if (event == null) return;

    for (final result in event.additionalResults) {
      _setMatchResult(result);
    }
    _setMatchResult(event.result);

    if (event.result.type == WordMatchType.mismatch) {
      unawaited(_haptics.notifyMismatch());
    }

    // Latency cannot be computed here: word.endMs is stream-relative (ms since
    // audio buffer start), not a wall-clock timestamp. Pass null until a
    // session-start anchor is added.
    _metrics.recordWordResult(
      isCorrect: event.result.isCorrect,
      isSkip: event.result.type == WordMatchType.skip,
      latencyMs: null,
    );
    _metrics.recordSpecialRuleMatch(event.matchSource);

    state = state.copyWith(
      wordPointer: event.pointer,
      matchResults: List.unmodifiable(_matchResults),
      transcript: state.transcript.clearInterim(),
    );

    if (event.isDone) {
      _reconnectTimer?.cancel();
      state = state.copyWith(
        status: LiveRecitationStatus.completed,
        completedAt: DateTime.now(),
      );
      _debugLog('session completed', sessionGeneration: _sessionGeneration);
      _cleanupCompletedConnection();
    }
  }

  Set<int> _terminalWordIndexesFor(
    String targetText, {
    int? surahNumber,
    int? ayahNumber,
  }) {
    final segments = targetText
        .split(RegExp(r'[\r\n]+'))
        .map((segment) => segment.trim())
        .where((segment) => segment.isNotEmpty);
    final indexes = <int>{};
    var cursor = 0;

    var ayahOffset = 0;
    for (final segment in segments) {
      final count = QuranArabicNormalizer.tokenize(
        segment,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber == null ? null : ayahNumber + ayahOffset,
      ).length;
      if (count == 0) continue;
      cursor += count;
      indexes.add(cursor - 1);
      ayahOffset++;
    }

    if (indexes.isEmpty && _expectedWords.isNotEmpty) {
      indexes.add(_expectedWords.length - 1);
    }
    return indexes;
  }

  void _setMatchResult(WordMatchResult result) {
    final resultIndex = result.expectedIndex;
    if (resultIndex >= 0 && resultIndex < _matchResults.length) {
      _matchResults[resultIndex] = result;
    }
  }

  void _onAudioError(Object error, StackTrace stack) {
    _scheduleReconnect(error: error);
  }

  void _onWsError(Object error, StackTrace stack, int connectionGeneration) {
    if (connectionGeneration != _activeConnectionGeneration) return;
    if (state.isReconnecting) return;
    _scheduleReconnect(error: error);
  }

  void _onWsDone(int connectionGeneration) {
    if (connectionGeneration != _activeConnectionGeneration) return;
    // Only reconnect if the session is still supposed to be active.
    // If status is already completed, this is the expected post-isDone close.
    if (state.isListening || state.isReconnecting) {
      _scheduleReconnect();
    }
  }

  // ── Cleanup ───────────────────────────────────────────────────────────────

  Future<void> _runCleanup() {
    final inFlight = _cleanupInFlight;
    if (inFlight != null) return inFlight;

    final cleanupGeneration = _invalidateActiveConnection();
    late final Future<void> future;
    future = _cleanup(invalidateConnection: false).whenComplete(() {
      if (cleanupGeneration == _activeConnectionGeneration) {
        _cleanupInFlight = null;
        _debugLog(
          'cleanup completed normally',
          connectionGeneration: cleanupGeneration,
        );
      } else {
        _debugLog(
          'stale cleanup state mutation ignored',
          connectionGeneration: cleanupGeneration,
        );
        if (!identical(_cleanupInFlight, future)) {
          _debugLog(
            'old cleanup completed after timeout',
            connectionGeneration: cleanupGeneration,
          );
        }
      }
    });
    _cleanupInFlight = future;
    return future;
  }

  Future<void> _cleanup({bool invalidateConnection = true}) async {
    if (invalidateConnection) {
      _invalidateActiveConnection();
    }
    final handle = _sttHandle;
    final wsSub = _wsSub;
    _sttHandle = null;
    _wsSub = null;

    handle?.keepAliveTimer?.cancel();
    handle?.keepAliveTimer = null;

    await wsSub?.cancel();
    await _sttSessionManager.close(handle);
  }

  void _cleanupCompletedConnection() {
    final cleanupGeneration = _invalidateActiveConnection();
    final handle = _sttHandle;
    final wsSub = _wsSub;
    _sttHandle = null;
    _wsSub = null;

    handle?.keepAliveTimer?.cancel();
    handle?.keepAliveTimer = null;

    late final Future<void> cleanup;
    cleanup = _cleanupCompletedHandle(handle, wsSub).whenComplete(() {
      if (cleanupGeneration == _activeConnectionGeneration) {
        _completedCleanupInFlight = null;
        _debugLog(
          'cleanup completed normally',
          connectionGeneration: cleanupGeneration,
        );
      } else {
        _debugLog(
          'stale cleanup state mutation ignored',
          connectionGeneration: cleanupGeneration,
        );
        if (!identical(_completedCleanupInFlight, cleanup)) {
          _debugLog(
            'old cleanup completed after timeout',
            connectionGeneration: cleanupGeneration,
          );
        }
      }
    });
    _completedCleanupInFlight = cleanup;
    unawaited(cleanup);
  }

  Future<void> _cleanupCompletedHandle(
    LiveSttSessionHandle? handle,
    StreamSubscription<dynamic>? wsSub,
  ) async {
    try {
      await _sttSessionManager.stopAudioOnly(handle);
    } catch (_) {}
    try {
      unawaited(wsSub?.cancel() ?? Future<void>.value());
    } catch (_) {}
    try {
      await _sttSessionManager.closeConnectionOnly(handle);
    } catch (_) {}
  }

  Future<void> _prepareForNewSession() async {
    _reconnectTimer?.cancel();
    _invalidateActiveConnection();

    if (_sttHandle != null || _wsSub != null) {
      await _runCleanup();
    } else {
      final cleanup = _cleanupInFlight;
      if (cleanup != null) {
        await cleanup;
        if (identical(_cleanupInFlight, cleanup)) {
          _cleanupInFlight = null;
        }
      }
    }

    await _waitForCompletedCleanup();
  }

  Future<void> _waitForCompletedCleanup() async {
    final cleanup = _completedCleanupInFlight;
    if (cleanup == null) return;

    _debugLog('cleanup wait started');
    try {
      await cleanup.timeout(_completedCleanupWaitTimeout);
      _debugLog('cleanup completed normally');
    } on TimeoutException {
      if (identical(_completedCleanupInFlight, cleanup)) {
        _completedCleanupInFlight = null;
      }
      _debugLog('cleanup timed out');
      if (kDebugMode) {
        debugPrint(
          'LiveRecitation completed cleanup timed out; continuing new session.',
        );
      }
    } catch (error, stack) {
      if (identical(_completedCleanupInFlight, cleanup)) {
        _completedCleanupInFlight = null;
      }
      if (kDebugMode) {
        debugPrint('LiveRecitation completed cleanup failed: $error\n$stack');
      }
    }
  }

  int _invalidateActiveConnection() {
    _activeConnectionGeneration = ++_connectionGeneration;
    return _activeConnectionGeneration;
  }

  void _reset() {
    _sequencer = null;
    _matchResults = [];
    _expectedWords = [];
    _lastProcessedWordEndMs = -1;
    _processedProviderWordKeys.clear();
    _metrics.reset();
  }

  int? _secondsToMilliseconds(Object? value) {
    if (value is! num) return null;
    return (value.toDouble() * 1000).round();
  }

  void _debugLog(
    String event, {
    int? sessionGeneration,
    int? connectionGeneration,
    LiveRecitationMode? mode,
    int? surahNumber,
    int? ayahNumber,
  }) {
    if (!kDebugMode) return;
    final parts = <String>[
      'LiveRecitation lifecycle: $event',
      if (sessionGeneration != null) 'sessionGeneration=$sessionGeneration',
      if (connectionGeneration != null)
        'connectionGeneration=$connectionGeneration',
      if (mode != null) 'mode=${mode.name}',
      if (surahNumber != null || ayahNumber != null)
        'ayah=${surahNumber ?? '-'}:${ayahNumber ?? '-'}',
    ];
    debugPrint(parts.join(' | '));
  }
}

class _LiveRecitationTuning {
  const _LiveRecitationTuning({
    required this.maxConsecutiveMismatches,
    required this.lookaheadWords,
    required this.lookbehindWords,
    required this.vowelConfidenceFloor,
  });

  final int maxConsecutiveMismatches;
  final int lookaheadWords;
  final int lookbehindWords;
  final double vowelConfidenceFloor;

  factory _LiveRecitationTuning.forMode(LiveRecitationMode mode) {
    return switch (mode) {
      LiveRecitationMode.mutalaah => const _LiveRecitationTuning(
        maxConsecutiveMismatches: 2,
        lookaheadWords: 4,
        lookbehindWords: 40,
        vowelConfidenceFloor: 0.70,
      ),
      LiveRecitationMode.hafazan => const _LiveRecitationTuning(
        maxConsecutiveMismatches: 3,
        lookaheadWords: 3,
        lookbehindWords: 64,
        vowelConfidenceFloor: 0.76,
      ),
      LiveRecitationMode.murajaah => const _LiveRecitationTuning(
        maxConsecutiveMismatches: 3,
        lookaheadWords: 2,
        lookbehindWords: 48,
        vowelConfidenceFloor: 0.82,
      ),
    };
  }
}

final liveRecitationControllerProvider =
    NotifierProvider<LiveRecitationController, LiveRecitationSession>(
      LiveRecitationController.new,
    );
