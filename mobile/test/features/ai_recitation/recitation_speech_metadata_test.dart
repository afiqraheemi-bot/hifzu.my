import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

void main() {
  test('serializes confidence alternatives duration and word timestamps', () {
    const metadata = RecitationSpeechMetadata(
      transcriptConfidence: 0.82,
      alternatives: [
        RecitationTranscriptAlternative(
          transcript: 'قل هو الله احد',
          confidence: 0.82,
        ),
        RecitationTranscriptAlternative(
          transcript: 'قل هو الرحمن احد',
          confidence: 0.41,
        ),
      ],
      words: [
        RecitationSpeechWord(
          text: 'قل',
          start: Duration(milliseconds: 0),
          end: Duration(milliseconds: 250),
          confidence: 0.9,
        ),
        RecitationSpeechWord(text: 'هو', confidence: 0.8),
      ],
      utterances: [
        RecitationSpeechUtterance(
          text: 'قل هو الله احد',
          start: Duration(milliseconds: 0),
          end: Duration(milliseconds: 1800),
          confidence: 0.82,
        ),
      ],
      duration: Duration(milliseconds: 1800),
    );

    final json = metadata.toJson();

    expect(json['transcript_confidence'], 0.82);
    expect(json['raw_audio_duration_ms'], 1800);
    expect(json['transcript_alternatives'], hasLength(2));
    expect(json['word_confidence'], hasLength(2));
    expect(json['word_timestamps'], [
      {'word': 'قل', 'start_ms': 0, 'end_ms': 250},
    ]);
    expect(json['utterance_timestamps'], [
      {
        'text': 'قل هو الله احد',
        'start_ms': 0,
        'end_ms': 1800,
        'confidence': 0.82,
      },
    ]);
  });

  test('does not fake word timestamps when unavailable', () {
    const metadata = RecitationSpeechMetadata(
      transcriptConfidence: 0.9,
      alternatives: [
        RecitationTranscriptAlternative(transcript: 'قل هو الله احد'),
      ],
    );

    final json = metadata.toJson();

    expect(metadata.hasTimestamps, isFalse);
    expect(json.containsKey('word_timestamps'), isFalse);
  });
}
