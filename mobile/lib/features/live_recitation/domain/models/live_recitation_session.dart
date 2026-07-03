import 'package:flutter/foundation.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';

/// Lifecycle states of a live recitation session.
enum LiveRecitationMode { mutalaah, hafazan, murajaah }

LiveRecitationMode liveRecitationModeFromName(String? name) => switch (name) {
  'mutalaah' => LiveRecitationMode.mutalaah,
  'murajaah' => LiveRecitationMode.murajaah,
  _ => LiveRecitationMode.hafazan,
};

enum LiveRecitationStatus {
  /// No session active.
  idle,

  /// Connecting to the STT WebSocket.
  connecting,

  /// Microphone open, STT streaming, word comparison active.
  listening,

  /// Connection lost; attempting automatic reconnection.
  reconnecting,

  /// Session completed normally (all expected words processed).
  completed,

  /// Session ended with an error — see [LiveRecitationSession.errorMessage].
  error,
}

/// The full state of an active or completed live recitation session.
///
/// Immutable — every state change produces a new instance.
@immutable
class LiveRecitationSession {
  const LiveRecitationSession({
    this.status = LiveRecitationStatus.idle,
    this.wordPointer = 0,
    this.matchResults = const [],
    this.transcript = const LiveTranscript(),
    this.errorMessage,
    this.connectedAt,
    this.completedAt,
  });

  final LiveRecitationStatus status;

  /// Current position in the expected word list (0-based).
  final int wordPointer;

  /// One entry per word compared so far. Length grows as recitation progresses.
  final List<WordMatchResult> matchResults;

  final LiveTranscript transcript;
  final String? errorMessage;

  /// Wall-clock time when the STT WebSocket connection was established.
  final DateTime? connectedAt;

  /// Wall-clock time when the session ended (normally or on error).
  final DateTime? completedAt;

  // ── Derived state ─────────────────────────────────────────────────────────

  bool get isIdle => status == LiveRecitationStatus.idle;
  bool get isConnecting => status == LiveRecitationStatus.connecting;
  bool get isListening => status == LiveRecitationStatus.listening;
  bool get isReconnecting => status == LiveRecitationStatus.reconnecting;
  bool get isCompleted => status == LiveRecitationStatus.completed;
  bool get hasError => status == LiveRecitationStatus.error;
  bool get isActive =>
      status == LiveRecitationStatus.connecting ||
      status == LiveRecitationStatus.listening ||
      status == LiveRecitationStatus.reconnecting;

  int get correctWords => matchResults.where((r) => r.isCorrect).length;

  int get mistakeWords => matchResults.where((r) => r.isMistake).length;

  Duration? get sessionDuration {
    if (connectedAt == null) return null;
    final end = completedAt ?? DateTime.now();
    return end.difference(connectedAt!);
  }

  // ── Copywiths ────────────────────────────────────────────────────────────

  LiveRecitationSession copyWith({
    LiveRecitationStatus? status,
    int? wordPointer,
    List<WordMatchResult>? matchResults,
    LiveTranscript? transcript,
    String? errorMessage,
    DateTime? connectedAt,
    DateTime? completedAt,
  }) {
    return LiveRecitationSession(
      status: status ?? this.status,
      wordPointer: wordPointer ?? this.wordPointer,
      matchResults: matchResults ?? this.matchResults,
      transcript: transcript ?? this.transcript,
      errorMessage: errorMessage ?? this.errorMessage,
      connectedAt: connectedAt ?? this.connectedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiveRecitationSession &&
          status == other.status &&
          wordPointer == other.wordPointer &&
          listEquals(matchResults, other.matchResults) &&
          transcript == other.transcript &&
          errorMessage == other.errorMessage &&
          connectedAt == other.connectedAt &&
          completedAt == other.completedAt;

  @override
  int get hashCode => Object.hash(
    status,
    wordPointer,
    Object.hashAll(matchResults),
    transcript,
    errorMessage,
    connectedAt,
    completedAt,
  );
}

/// Thrown during session start for permanent, non-retryable failures.
///
/// Use this for failures where retrying would not help: expired credentials,
/// denied microphone permission, or any other unrecoverable error. The
/// controller handles these by surfacing an immediate error state.
class LiveRecitationStartException implements Exception {
  const LiveRecitationStartException(this.message);

  final String message;

  @override
  String toString() => message;
}
