import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_word_sequencer.dart';

void main() {
  group('QuranArabicNormalizer', () {
    test('tokenizes ayah text without mutating rendering text', () {
      const text = 'قُلْ هُوَ ٱللَّهُ أَحَدٌ ۝١';

      expect(QuranArabicNormalizer.tokenize(text), ['قل', 'هو', 'الله', 'احد']);
      expect(text, 'قُلْ هُوَ ٱللَّهُ أَحَدٌ ۝١');
    });

    test('removes Quran annotation tokens from live matching text', () {
      const text = 'إِذَا جَاءَ نَصْرُ اللَّهِ ج';

      // ء→'' rule removes trailing hamza: جَاءَ → جا
      expect(QuranArabicNormalizer.tokenize(text), [
        'اذا',
        'جا',
        'نصر',
        'الله',
      ]);
      expect(QuranArabicNormalizer.isAnnotationToken('ج'), isTrue);
    });
  });

  group('LiveTranscriptWord', () {
    test('exposes timestamp durations in milliseconds', () {
      const word = LiveTranscriptWord(
        text: 'الله',
        normalizedText: 'الله',
        confidence: 0.97,
        startMs: 1250,
        endMs: 1710,
        isFinal: true,
      );

      expect(word.startTime, const Duration(milliseconds: 1250));
      expect(word.endTime, const Duration(milliseconds: 1710));
    });
  });

  group('LiveRecitationSession', () {
    test('tracks derived counts from immutable match results', () {
      const session = LiveRecitationSession(
        status: LiveRecitationStatus.listening,
        wordPointer: 2,
        matchResults: [
          WordMatchResult(
            type: WordMatchType.match,
            expectedWord: 'قل',
            expectedIndex: 0,
            receivedWord: 'قل',
          ),
          WordMatchResult(
            type: WordMatchType.mismatch,
            expectedWord: 'هو',
            expectedIndex: 1,
            receivedWord: 'هم',
          ),
        ],
        transcript: LiveTranscript(
          finalWords: [
            LiveTranscriptWord(text: 'قل', normalizedText: 'قل', isFinal: true),
          ],
        ),
      );

      expect(session.isListening, isTrue);
      expect(session.correctWords, 1);
      expect(session.mistakeWords, 1);
      expect(
        session.copyWith(status: LiveRecitationStatus.completed).isCompleted,
        isTrue,
      );
    });
  });

  group('QuranWordSequencer', () {
    test('matches final words in order and completes the ayah', () {
      final sequencer = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو', 'الله', 'احد'],
        sessionStart: DateTime(2026),
      );

      final events = [
        'قل',
        'هو',
        'الله',
        'احد',
      ].map((word) => sequencer.advance(_word(word))).toList();

      expect(events.map((event) => event?.result.type), [
        WordMatchType.match,
        WordMatchType.match,
        WordMatchType.match,
        WordMatchType.match,
      ]);
      expect(sequencer.isDone, isTrue);
      expect(events.last?.isDone, isTrue);
    });

    test('uses lookahead so one skipped word does not block later words', () {
      final sequencer = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو', 'الله', 'احد'],
        sessionStart: DateTime(2026),
      );

      expect(sequencer.advance(_word('قل'))?.result.type, WordMatchType.match);
      final event = sequencer.advance(_word('الله'));

      expect(event?.result.type, WordMatchType.match);
      expect(event?.result.expectedIndex, 2);
      expect(event?.pointer, 3);
      expect(sequencer.currentExpected, 'احد');
    });

    test('records mismatch without advancing until threshold is reached', () {
      final sequencer = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو'],
        maxConsecutiveMismatches: 2,
        sessionStart: DateTime(2026),
      );

      final first = sequencer.advance(_word('لم'));
      final second = sequencer.advance(_word('لن'));

      expect(first?.result.type, WordMatchType.mismatch);
      expect(first?.pointer, 0);
      expect(second?.result.type, WordMatchType.mismatch);
      expect(second?.pointer, 1);
      expect(sequencer.pointer, 1);
      expect(sequencer.currentExpected, 'هو');
    });

    test('can force skip current expected word', () {
      final sequencer = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو'],
        sessionStart: DateTime(2026),
      );

      final event = sequencer.skip();

      expect(event?.result.type, WordMatchType.skip);
      expect(event?.result.expectedIndex, 0);
      expect(event?.pointer, 1);
      expect(sequencer.currentExpected, 'هو');
    });
  });
}

LiveTranscriptWord _word(String normalized, {double confidence = 0.95}) {
  return LiveTranscriptWord(
    text: normalized,
    normalizedText: normalized,
    confidence: confidence,
    isFinal: true,
  );
}
