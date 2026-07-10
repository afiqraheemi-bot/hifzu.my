import 'package:flutter/foundation.dart';

/// Lightweight metrics collected during a live recitation session.
///
/// Amendment 9 — track: connection time, average latency, disconnects,
/// session duration, false mismatch count.
///
/// These are flushed to analytics at session end, not on every event.
@immutable
class LiveRecitationMetricsSnapshot {
  const LiveRecitationMetricsSnapshot({
    this.connectionTimeMs,
    this.averageLatencyMs,
    this.disconnectCount = 0,
    this.sessionDurationMs = 0,
    this.falseMismatchCount = 0,
    this.totalWords = 0,
    this.correctWords = 0,
    this.skippedWords = 0,
    this.specialRuleMatches = const {},
  });

  final int? connectionTimeMs;
  final double? averageLatencyMs;
  final int disconnectCount;
  final int sessionDurationMs;
  final int falseMismatchCount;
  final int totalWords;
  final int correctWords;
  final int skippedWords;
  final Map<String, int> specialRuleMatches;

  int get mistakeWords => totalWords - correctWords - skippedWords;
  double get accuracyRatio => totalWords == 0 ? 0.0 : correctWords / totalWords;

  Map<String, Object?> toAnalyticsPayload() => {
    'connection_time_ms': connectionTimeMs,
    'average_latency_ms': averageLatencyMs,
    'disconnect_count': disconnectCount,
    'session_duration_ms': sessionDurationMs,
    'false_mismatch_count': falseMismatchCount,
    'total_words': totalWords,
    'correct_words': correctWords,
    'skipped_words': skippedWords,
    'mistake_words': mistakeWords,
    'accuracy_ratio': accuracyRatio,
    'special_rule_matches': specialRuleMatches,
  };
}

/// Mutable accumulator — mutated only inside [LiveRecitationController].
/// Callers receive immutable [LiveRecitationMetricsSnapshot] snapshots.
class LiveRecitationMetrics {
  DateTime? _connectStart;
  DateTime? _sessionStart;
  int _disconnectCount = 0;
  int _totalWords = 0;
  int _correctWords = 0;
  int _skippedWords = 0;
  int _falseMismatchCount = 0;
  final Map<String, int> _specialRuleMatches = {};
  final List<int> _latencySamplesMs = [];

  void recordConnectStart() => _connectStart = DateTime.now();

  void recordConnected() {
    if (_connectStart != null) {
      _latencySamplesMs.add(
        DateTime.now().difference(_connectStart!).inMilliseconds,
      );
    }
    _sessionStart = DateTime.now();
  }

  void recordDisconnect() => _disconnectCount++;

  void recordWordResult({
    required bool isCorrect,
    required bool isSkip,
    int? latencyMs,
  }) {
    _totalWords++;
    if (isCorrect) _correctWords++;
    if (isSkip) _skippedWords++;
    if (latencyMs != null) _latencySamplesMs.add(latencyMs);
  }

  void recordFalseMismatch() => _falseMismatchCount++;

  void recordSpecialRuleMatch(String source) {
    if (source == 'exact') return;
    _specialRuleMatches[source] = (_specialRuleMatches[source] ?? 0) + 1;
  }

  LiveRecitationMetricsSnapshot snapshot() {
    final sessionMs = _sessionStart != null
        ? DateTime.now().difference(_sessionStart!).inMilliseconds
        : 0;
    final connectionMs = _connectStart != null && _sessionStart != null
        ? _sessionStart!.difference(_connectStart!).inMilliseconds
        : null;
    final avgLatency = _latencySamplesMs.isEmpty
        ? null
        : _latencySamplesMs.reduce((a, b) => a + b) / _latencySamplesMs.length;

    return LiveRecitationMetricsSnapshot(
      connectionTimeMs: connectionMs,
      averageLatencyMs: avgLatency,
      disconnectCount: _disconnectCount,
      sessionDurationMs: sessionMs,
      falseMismatchCount: _falseMismatchCount,
      totalWords: _totalWords,
      correctWords: _correctWords,
      skippedWords: _skippedWords,
      specialRuleMatches: Map.unmodifiable(_specialRuleMatches),
    );
  }

  void reset() {
    _connectStart = null;
    _sessionStart = null;
    _disconnectCount = 0;
    _totalWords = 0;
    _correctWords = 0;
    _skippedWords = 0;
    _falseMismatchCount = 0;
    _specialRuleMatches.clear();
    _latencySamplesMs.clear();
  }
}
