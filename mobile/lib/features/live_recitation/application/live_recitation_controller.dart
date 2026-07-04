import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_haptics.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_metrics.dart';
import 'package:hifzu_mobile/features/live_recitation/application/speech_audio_streamer.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_remote_data_source.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_socket.dart';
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

  late LiveSttRemoteDataSource _dataSource;
  late SpeechAudioStreamer _streamer;
  late LiveSttSocketConnector _socketConnector;
  late LiveRecitationHaptics _haptics;

  // ── Internal state ────────────────────────────────────────────────────────

  LiveSttSocketConnection? _ws;
  StreamSubscription<dynamic>? _wsSub;
  StreamSubscription<Uint8List>? _audioSub;
  QuranWordSequencer? _sequencer;
  List<WordMatchResult> _matchResults = [];
  List<String> _expectedDisplay = [];
  final _metrics = LiveRecitationMetrics();
  int _lastProcessedWordEndMs = -1;
  int _audioChunkCount = 0;
  final List<int> _firstAudioChunkSizes = [];
  int _wsMessageCount = 0;
  int _interimMessageCount = 0;
  int _finalMessageCount = 0;

  // ── Reconnect state ───────────────────────────────────────────────────────

  int _reconnectAttempts = 0;
  static const _maxReconnects = 3;
  static const _keepAliveInterval = Duration(seconds: 5);
  Timer? _reconnectTimer;
  Timer? _keepAliveTimer;

  @override
  LiveRecitationSession build() {
    _dataSource = ref.read(liveSttRemoteDataSourceProvider);
    _streamer = ref.read(speechAudioStreamerProvider);
    _socketConnector = ref.read(liveSttSocketConnectorProvider);
    _haptics = ref.read(liveRecitationHapticsProvider);

    ref.onDispose(() {
      _reconnectTimer?.cancel();
      _cleanup();
    });

    return const LiveRecitationSession();
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Begin a live session for the given target text.
  ///
  /// [targetText] is the concatenated Uthmani text to recite.
  /// The text is tokenized and normalized internally; the original
  /// Uthmani display words are preserved separately for the UI.
  Future<void> start(String targetText) async {
    if (state.isActive) return;

    _reset();
    _reconnectAttempts = 0;
    _expectedDisplay = QuranArabicNormalizer.tokenize(targetText);
    final expectedNorm = _expectedDisplay
        .map(QuranArabicNormalizer.normalizeForComparison)
        .toList();

    _sequencer = QuranWordSequencer(
      expectedNormalized: expectedNorm,
      sessionStart: DateTime.now(),
    );

    _matchResults = List.generate(
      expectedNorm.length,
      (i) => WordMatchResult.pending(_expectedDisplay[i], i),
    );

    state = state.copyWith(
      status: LiveRecitationStatus.connecting,
      matchResults: List.unmodifiable(_matchResults),
      connectedAt: DateTime.now(),
    );

    await _openConnection();
  }

  /// Stop the session manually (called on page dispose / navigation back).
  Future<void> stop() async {
    if (!state.isActive) return;
    _reconnectTimer?.cancel();
    await _cleanup();
    state = state.copyWith(
      status: LiveRecitationStatus.completed,
      completedAt: DateTime.now(),
    );
  }

  // ── Connection ────────────────────────────────────────────────────────────

  Future<void> _openConnection() async {
    _metrics.recordConnectStart();

    try {
      final credential = await _dataSource.createSession();
      if (credential.isExpired) {
        throw const LiveRecitationStartException(
          'Live STT credential has expired.',
        );
      }

      _ws = _socketConnector.connect(credential);
      _metrics.recordConnected();
      _debugLog(
        'LiveRecitation websocket connected provider=${credential.provider} '
        'encoding=${credential.encoding} sampleRate=${credential.sampleRate} '
        'channels=${credential.channels}',
      );

      state = state.copyWith(
        status: LiveRecitationStatus.listening,
        connectedAt: DateTime.now(),
      );

      _wsSub = _ws!.stream.listen(
        _onWsMessage,
        onError: _onWsError,
        onDone: _onWsDone,
        cancelOnError: false,
      );
      _startKeepAlive();

      final audioStream = await _streamer.start();
      _debugLog('LiveRecitation microphone stream started');
      _audioSub = audioStream.listen(_onAudioChunk, onError: _onAudioError);
    } on LiveRecitationStartException catch (e) {
      // Permanent failure (e.g. expired credential) — do not retry.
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
      unawaited(_cleanup());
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

    _keepAliveTimer?.cancel();
    _keepAliveTimer = null;

    // Tear down old connection without transitioning state
    try {
      _ws?.sendCloseStream();
    } catch (_) {}
    await _wsSub?.cancel();
    _wsSub = null;
    await _ws?.close();
    _ws = null;
    await _audioSub?.cancel();
    _audioSub = null;
    await _streamer.stop();

    // Reconnect preserving sequencer and match state
    await _openConnection();
  }

  // ── WebSocket events ─────────────────────────────────────────────────────

  void _onWsMessage(dynamic raw) {
    if (raw is! String) return;
    _wsMessageCount++;

    final Map<String, dynamic> payload;
    try {
      payload = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      _debugLog('LiveRecitation ignored non-JSON websocket message');
      return;
    }

    final results = payload['channel']?['alternatives'] as List?;
    if (results == null || results.isEmpty) {
      _debugLog('LiveRecitation websocket message without alternatives');
      return;
    }

    final alternative = results.first as Map<String, dynamic>;
    final isFinal = payload['is_final'] as bool? ?? false;
    if (isFinal) {
      _finalMessageCount++;
    } else {
      _interimMessageCount++;
    }
    final words = alternative['words'] as List? ?? [];
    final transcript = (alternative['transcript'] as String? ?? '').trim();

    _debugLog(
      'LiveRecitation matching rawTranscript="$transcript" '
      'message=$_wsMessageCount final=$isFinal '
      'interim=$_interimMessageCount finalCount=$_finalMessageCount '
      'words=${words.length}',
    );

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

    _debugLog(
      'LiveRecitation processed $processedWords word(s); '
      'pointer=${state.wordPointer}',
    );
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
    final endMs = word.endMs;
    if (endMs == null) return false;
    return endMs <= _lastProcessedWordEndMs;
  }

  void _markProviderWordProcessed(LiveTranscriptWord word) {
    final endMs = word.endMs;
    if (endMs == null) return;
    if (endMs > _lastProcessedWordEndMs) {
      _lastProcessedWordEndMs = endMs;
    }
  }

  void _processWord(LiveTranscriptWord word) {
    final pointerBefore = state.wordPointer;
    final expectedWord = _expectedDisplayWord(pointerBefore);
    final expectedNorm = _sequencer?.currentExpected;
    _debugLog(
      'LiveRecitation matching before '
      'pointer=$pointerBefore '
      'deepgramWord="${word.text}" '
      'deepgramNorm="${word.normalizedText}" '
      'expectedWord="${expectedWord ?? '-'}" '
      'expectedNorm="${expectedNorm ?? '-'}"',
    );

    final event = _sequencer?.advance(word);
    if (event == null) {
      _debugLog(
        'LiveRecitation matching reject '
        'pointerBefore=$pointerBefore reason=sequencer_done_or_missing',
      );
      return;
    }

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

    state = state.copyWith(
      wordPointer: event.pointer,
      matchResults: List.unmodifiable(_matchResults),
      transcript: state.transcript.addFinalWord(word),
    );

    _debugLog(
      'LiveRecitation matching result '
      'pointerBefore=$pointerBefore '
      'pointerAfter=${event.pointer} '
      'type=${event.result.type.name} '
      'reason=${_debugReasonFor(event, word, expectedNorm)} '
      'skipped=${event.additionalResults.map((r) => r.expectedWord).join('|')}',
    );

    if (event.isDone) {
      _reconnectTimer?.cancel();
      state = state.copyWith(
        status: LiveRecitationStatus.completed,
        completedAt: DateTime.now(),
      );
      unawaited(_cleanup());
    }
  }

  void _setMatchResult(WordMatchResult result) {
    final resultIndex = result.expectedIndex;
    if (resultIndex >= 0 && resultIndex < _matchResults.length) {
      _matchResults[resultIndex] = result;
    }
  }

  void _onAudioChunk(Uint8List chunk) {
    _audioChunkCount++;
    if (_firstAudioChunkSizes.length < 5) {
      _firstAudioChunkSizes.add(chunk.lengthInBytes);
      _debugLog(
        'LiveRecitation audio chunk #$_audioChunkCount '
        'bytes=${chunk.lengthInBytes} firstSizes=$_firstAudioChunkSizes',
      );
    }

    try {
      _ws?.sendAudio(chunk);
      if (_audioChunkCount <= 5) {
        _debugLog('LiveRecitation sent audio chunk #$_audioChunkCount');
      }
    } catch (_) {
      // WebSocket closed — reconnect will handle it
    }
  }

  void _onAudioError(Object error, StackTrace stack) {
    _scheduleReconnect(error: error);
  }

  void _onWsError(Object error, StackTrace stack) {
    _scheduleReconnect(error: error);
  }

  void _onWsDone() {
    // Only reconnect if the session is still supposed to be active.
    // If status is already completed, this is the expected post-isDone close.
    if (state.isListening || state.isReconnecting) {
      _scheduleReconnect();
    }
  }

  // ── Cleanup ───────────────────────────────────────────────────────────────

  Future<void> _cleanup() async {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = null;

    await _audioSub?.cancel();
    _audioSub = null;
    await _streamer.stop();

    try {
      _ws?.sendCloseStream();
    } catch (_) {}

    await _wsSub?.cancel();
    _wsSub = null;
    await _ws?.close();
    _ws = null;
  }

  void _startKeepAlive() {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = Timer.periodic(_keepAliveInterval, (_) {
      if (!state.isActive) return;
      try {
        _ws?.sendKeepAlive();
      } catch (_) {}
    });
  }

  void _reset() {
    _sequencer = null;
    _matchResults = [];
    _expectedDisplay = [];
    _lastProcessedWordEndMs = -1;
    _audioChunkCount = 0;
    _firstAudioChunkSizes.clear();
    _wsMessageCount = 0;
    _interimMessageCount = 0;
    _finalMessageCount = 0;
    _metrics.reset();
  }

  int? _secondsToMilliseconds(Object? value) {
    if (value is! num) return null;
    return (value.toDouble() * 1000).round();
  }

  String? _expectedDisplayWord(int pointer) {
    if (pointer < 0 || pointer >= _expectedDisplay.length) return null;
    return _expectedDisplay[pointer];
  }

  String _debugReasonFor(
    WordMatchEvent event,
    LiveTranscriptWord word,
    String? expectedNorm,
  ) {
    return switch (event.result.type) {
      WordMatchType.match =>
        word.normalizedText == expectedNorm
            ? 'exact_normalized_match'
            : 'lookahead_recovery_match',
      WordMatchType.skip => 'expected_word_skipped',
      WordMatchType.pending => 'pending',
      WordMatchType.mismatch =>
        'normalized_mismatch_no_lookahead received="${word.normalizedText}" expected="${expectedNorm ?? '-'}"',
    };
  }

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }
}

final liveRecitationControllerProvider =
    NotifierProvider<LiveRecitationController, LiveRecitationSession>(
      LiveRecitationController.new,
    );
