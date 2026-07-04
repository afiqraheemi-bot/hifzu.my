import 'package:flutter/foundation.dart';

/// A single word received from the streaming STT provider.
///
/// [text] is the raw word as transcribed.
/// [normalizedText] is pre-computed for comparison — never used for rendering.
/// [isFinal] follows the provider's own finalization concept (e.g. Deepgram
/// `is_final`). Live Recitation may still process timestamped interim words
/// for low-latency highlighting; duplicate final words are de-duplicated by
/// provider timestamps before reaching the UI.
@immutable
class LiveTranscriptWord {
  const LiveTranscriptWord({
    required this.text,
    required this.normalizedText,
    this.confidence,
    this.startMs,
    this.endMs,
    this.isFinal = false,
  });

  final String text;
  final String normalizedText;
  final double? confidence;
  final int? startMs;
  final int? endMs;
  final bool isFinal;

  Duration? get startTime =>
      startMs != null ? Duration(milliseconds: startMs!) : null;

  Duration? get endTime =>
      endMs != null ? Duration(milliseconds: endMs!) : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiveTranscriptWord &&
          text == other.text &&
          normalizedText == other.normalizedText &&
          confidence == other.confidence &&
          startMs == other.startMs &&
          endMs == other.endMs &&
          isFinal == other.isFinal;

  @override
  int get hashCode =>
      Object.hash(text, normalizedText, confidence, startMs, endMs, isFinal);

  @override
  String toString() =>
      'LiveTranscriptWord(text: $text, confidence: $confidence, '
      'isFinal: $isFinal)';
}
