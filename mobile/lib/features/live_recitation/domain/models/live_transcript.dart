import 'package:flutter/foundation.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';

/// Accumulates all words received from the streaming STT provider
/// during a single recitation session.
///
/// Immutable — every update produces a new instance.
@immutable
class LiveTranscript {
  const LiveTranscript({this.finalWords = const [], this.interimText = ''});

  /// Words accepted by the live alignment engine, in order received.
  ///
  /// These are usually final provider words, but may include timestamped
  /// interim words for low-latency live highlighting.
  final List<LiveTranscriptWord> finalWords;

  /// Current in-progress (non-final) partial transcript from the provider.
  final String interimText;

  String get fullText => finalWords.map((w) => w.text).join(' ');

  bool get isEmpty => finalWords.isEmpty && interimText.isEmpty;

  LiveTranscript addFinalWord(LiveTranscriptWord word) {
    return LiveTranscript(finalWords: [...finalWords, word], interimText: '');
  }

  LiveTranscript withInterim(String text) {
    return LiveTranscript(finalWords: finalWords, interimText: text);
  }

  LiveTranscript clearInterim() {
    return LiveTranscript(finalWords: finalWords);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiveTranscript &&
          listEquals(finalWords, other.finalWords) &&
          interimText == other.interimText;

  @override
  int get hashCode => Object.hash(Object.hashAll(finalWords), interimText);
}
