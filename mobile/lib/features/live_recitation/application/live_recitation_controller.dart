import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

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
  final _processedProviderWordKeys = <String>{};
  int _lastProcessedWordEndMs = -1;
  int _connectionGeneration = 0;
  int _activeConnectionGeneration = 0;

  // ── Reconnect state ───────────────────────────────────────────────────────

  int _reconnectAttempts = 0;
  static const _maxReconnects = 3;
  static const _keepAliveInterval = Duration(seconds: 5);
  Timer? _reconnectTimer;
  Timer? _keepAliveTimer;
  Future<void>? _cleanupInFlight;

  @override
  LiveRecitationSession build() {
    _dataSource = ref.read(liveSttRemoteDataSourceProvider);
    _streamer = ref.read(speechAudioStreamerProvider);
    _socketConnector = ref.read(liveSttSocketConnectorProvider);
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

    state = LiveRecitationSession(
      status: LiveRecitationStatus.connecting,
      wordPointer: 0,
      matchResults: List.unmodifiable(_matchResults),
      connectedAt: DateTime.now(),
    );

    await _openConnection();
  }

  /// Restart the current live session with the same target.
  ///
  /// Used by the result screen retry action. It waits for any previous
  /// microphone/WebSocket cleanup to finish before opening a fresh stream.
  Future<void> restart(String targetText) async {
    _reconnectTimer?.cancel();
    await _runCleanup();
    state = state.copyWith(status: LiveRecitationStatus.idle);
    await start(targetText);
  }

  /// Stop the session manually (called on page dispose / navigation back).
  Future<void> stop() async {
    if (!state.isActive) return;
    _reconnectTimer?.cancel();
    await _runCleanup();
    state = state.copyWith(
      status: LiveRecitationStatus.completed,
      completedAt: DateTime.now(),
    );
  }

  // ── Connection ────────────────────────────────────────────────────────────

  Future<void> _openConnection() async {
    _metrics.recordConnectStart();

    try {
      final preferredSampleRate = SpeechAudioStreamer.preferredSampleRate();
      final credential = await _dataSource.createSession(
        sampleRate: preferredSampleRate,
        channels: SpeechAudioStreamer.channels,
        encoding: 'linear16',
      );
      if (credential.isExpired) {
        throw const LiveRecitationStartException(
          'Live STT credential has expired.',
        );
      }

      final connectionGeneration = ++_connectionGeneration;
      _activeConnectionGeneration = connectionGeneration;
      _ws = _socketConnector.connect(credential);
      _metrics.recordConnected();

      state = state.copyWith(
        status: LiveRecitationStatus.listening,
        connectedAt: DateTime.now(),
      );

      _wsSub = _ws!.stream.listen(
        (raw) => _onWsMessage(raw, connectionGeneration),
        onError: (Object error, StackTrace stack) =>
            _onWsError(error, stack, connectionGeneration),
        onDone: () => _onWsDone(connectionGeneration),
        cancelOnError: false,
      );
      _startKeepAlive();

      final audioStream = await _streamer.start();
      _audioSub = audioStream.listen(_onAudioChunk, onError: _onAudioError);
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
    _lastProcessedWordEndMs = -1;
    _processedProviderWordKeys.clear();
    _sequencer?.resetTransientState();

    // Reconnect preserving pointer and match results; transient state is reset
    // above so accumulated mismatches do not carry over to the new connection.
    await _openConnection();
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
    if (_processedProviderWordKeys.contains(_providerWordKey(word))) return true;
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
      _cleanupCompletedConnection();
    }
  }

  void _setMatchResult(WordMatchResult result) {
    final resultIndex = result.expectedIndex;
    if (resultIndex >= 0 && resultIndex < _matchResults.length) {
      _matchResults[resultIndex] = result;
    }
  }

  void _onAudioChunk(Uint8List chunk) {
    try {
      _ws?.sendAudio(chunk);
    } catch (_) {
      // WebSocket closed — reconnect will handle it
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

    final future = _cleanup().whenComplete(() {
      _cleanupInFlight = null;
    });
    _cleanupInFlight = future;
    return future;
  }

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

  void _cleanupCompletedConnection() {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = null;

    unawaited(_audioSub?.cancel() ?? Future<void>.value());
    _audioSub = null;
    unawaited(_streamer.stop());

    try {
      _ws?.sendCloseStream();
    } catch (_) {}

    final ws = _ws;
    final wsSub = _wsSub;
    _ws = null;
    _wsSub = null;
    unawaited(wsSub?.cancel() ?? Future<void>.value());
    unawaited(ws?.close() ?? Future<void>.value());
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
    _processedProviderWordKeys.clear();
    _metrics.reset();
  }

  int? _secondsToMilliseconds(Object? value) {
    if (value is! num) return null;
    return (value.toDouble() * 1000).round();
  }
}

final liveRecitationControllerProvider =
    NotifierProvider<LiveRecitationController, LiveRecitationSession>(
      LiveRecitationController.new,
    );
