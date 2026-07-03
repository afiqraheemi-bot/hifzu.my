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
      _audioSub = audioStream.listen(
        _onAudioChunk,
        onError: _onAudioError,
      );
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
    final delay = Duration(milliseconds: 1000 * (1 << (_reconnectAttempts - 1)));
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, _doReconnect);
  }

  Future<void> _doReconnect() async {
    if (!state.isReconnecting) return;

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

    final Map<String, dynamic> payload;
    try {
      payload = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final results = payload['channel']?['alternatives'] as List?;
    if (results == null || results.isEmpty) return;

    final alternative = results.first as Map<String, dynamic>;
    final isFinal = payload['is_final'] as bool? ?? false;
    final words = alternative['words'] as List? ?? [];

    if (isFinal) {
      for (final wordData in words) {
        if (wordData is! Map<String, dynamic>) continue;
        final rawWord = (wordData['word'] as String? ?? '').trim();
        if (rawWord.isEmpty) continue;

        final endMs = _secondsToMilliseconds(wordData['end']);
        final startMs = _secondsToMilliseconds(wordData['start']);

        final word = LiveTranscriptWord(
          text: rawWord,
          normalizedText: QuranArabicNormalizer.normalizeForComparison(rawWord),
          confidence: (wordData['confidence'] as num?)?.toDouble(),
          startMs: startMs,
          endMs: endMs,
          isFinal: true,
        );

        _processWord(word);
      }
    } else {
      final interimText = (alternative['transcript'] as String? ?? '').trim();
      state = state.copyWith(
        transcript: state.transcript.withInterim(interimText),
      );
    }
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

    final latencyMs = word.endMs != null
        ? DateTime.now().millisecondsSinceEpoch - word.endMs!
        : null;

    _metrics.recordWordResult(
      isCorrect: event.result.isCorrect,
      isSkip: event.result.type == WordMatchType.skip,
      latencyMs: latencyMs,
    );

    state = state.copyWith(
      wordPointer: event.pointer,
      matchResults: List.unmodifiable(_matchResults),
      transcript: state.transcript.addFinalWord(word),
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
    try {
      _ws?.sendAudio(chunk);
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
    _metrics.reset();
  }

  int? _secondsToMilliseconds(Object? value) {
    if (value is! num) return null;
    return (value.toDouble() * 1000).round();
  }
}

class LiveRecitationStartException implements Exception {
  const LiveRecitationStartException(this.message);

  final String message;

  @override
  String toString() => message;
}

final liveRecitationControllerProvider =
    NotifierProvider<LiveRecitationController, LiveRecitationSession>(
      LiveRecitationController.new,
    );
