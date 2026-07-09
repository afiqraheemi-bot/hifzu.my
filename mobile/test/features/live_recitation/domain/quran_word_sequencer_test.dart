import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_word_sequencer.dart';

// Helper to build a final word with normalized text pre-computed.
LiveTranscriptWord _word(String text, {double? confidence}) {
  return LiveTranscriptWord(
    text: text,
    normalizedText: text, // normalized form — tests supply already-normalized
    confidence: confidence,
    isFinal: true,
  );
}

void main() {
  group('QuranWordSequencer — basic matching', () {
    test('exact match advances pointer and returns match type', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل', 'هو', 'الله']);

      final event = seq.advance(_word('قل'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.match);
      expect(event.result.expectedIndex, 0);
      expect(event.result.receivedWord, 'قل');
      expect(seq.pointer, 1);
    });

    test('processes all matching words in order', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو', 'الله', 'احد'],
      );

      final words = ['قل', 'هو', 'الله', 'احد'];
      for (var i = 0; i < words.length; i++) {
        final event = seq.advance(_word(words[i]));
        expect(event!.result.type, WordMatchType.match);
        expect(event.result.expectedIndex, i);
      }

      expect(seq.isDone, isTrue);
    });

    test('isDone is true only after last word', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل', 'هو']);

      expect(seq.isDone, isFalse);
      seq.advance(_word('قل'));
      expect(seq.isDone, isFalse);
      seq.advance(_word('هو'));
      expect(seq.isDone, isTrue);
    });

    test('advance returns null when already done', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل']);
      seq.advance(_word('قل'));
      expect(seq.advance(_word('هو')), isNull);
    });

    test('accumulates split STT words into one expected Quran token', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'ياايها', 'الكافرون'],
      );

      expect(seq.advance(_word('قل'))?.result.type, WordMatchType.match);
      expect(seq.advance(_word('يا')), isNull);
      final splitMatch = seq.advance(_word('ايها'));
      expect(splitMatch, isNotNull);
      expect(splitMatch!.result.type, WordMatchType.match);
      expect(splitMatch.result.expectedIndex, 1);
      expect(splitMatch.result.receivedWord, 'يا ايها');
      expect(splitMatch.pointer, 2);
      expect(seq.advance(_word('الكافرون'))?.isDone, isTrue);
    });

    test('Al-Kafirun ayah 1 completes with split يا ايها phrase', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'ياايها', 'الكافرون'],
      );

      final events = [
        seq.advance(_word('قل')),
        seq.advance(_word('يا')),
        seq.advance(_word('ايها')),
        seq.advance(_word('الكافرون')),
      ];

      expect(events[0]!.result.type, WordMatchType.match);
      expect(events[1], isNull);
      expect(events[2]!.result.type, WordMatchType.match);
      expect(events[3]!.result.type, WordMatchType.match);
      expect(seq.isDone, isTrue);
    });

    test('matches Al-Fatihah ar-rahman with common STT spelling الرحمن', () {
      final seq = QuranWordSequencer(expectedNormalized: ['الرحمن', 'الرحيم']);

      final event = seq.advance(_word('الرحمن'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.match);
      expect(event.result.expectedWord, 'الرحمن');
      expect(event.pointer, 1);
      expect(seq.currentExpected, 'الرحيم');
    });

    test('matches split alif-lam rahman transcript as one Quran token', () {
      final seq = QuranWordSequencer(expectedNormalized: ['الرحمن', 'الرحيم']);

      expect(seq.advance(_word('ال')), isNull);
      final event = seq.advance(_word('رحمن'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.match);
      expect(event.result.receivedWord, 'ال رحمن');
      expect(event.pointer, 1);
    });

    test('Al-Fatihah ayah 2 completes with Deepgram-style tokens', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ',
        ),
      );

      final events = [
        seq.advance(_word('الحمد')),
        seq.advance(_word('لله')),
        seq.advance(_word('رب')),
        seq.advance(_word('العالمين')),
      ];

      expect(events.map((event) => event?.result.type), [
        WordMatchType.match,
        WordMatchType.match,
        WordMatchType.match,
        WordMatchType.match,
      ]);
      expect(seq.isDone, isTrue);
    });

    test('Al-Fatihah ayah 3 completes with Deepgram-style tokens', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
        ),
      );

      final events = [
        seq.advance(_word('الرحمن')),
        seq.advance(_word('الرحيم')),
      ];

      expect(events.map((event) => event?.result.type), [
        WordMatchType.match,
        WordMatchType.match,
      ]);
      expect(seq.isDone, isTrue);
    });
  });

  group('QuranWordSequencer — mismatch handling', () {
    test('mismatch does not advance pointer immediately', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو'],
        maxConsecutiveMismatches: 3,
      );

      seq.advance(_word('الله')); // mismatch
      expect(seq.pointer, 0);
    });

    test('mismatch event carries correct type and received word', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل']);

      final event = seq.advance(_word('هو'));

      expect(event!.result.type, WordMatchType.mismatch);
      expect(event.result.receivedWord, 'هو');
      expect(event.result.expectedWord, 'قل');
    });

    test('wrong letter is rejected and does not advance pointer', () {
      final seq = QuranWordSequencer(expectedNormalized: ['الكافرون']);

      final event = seq.advance(_word('الكابرون'));

      expect(event!.result.type, WordMatchType.mismatch);
      expect(event.result.receivedWord, 'الكابرون');
      expect(seq.pointer, 0);
    });

    test('rahman normalization does not accept unrelated word', () {
      final seq = QuranWordSequencer(expectedNormalized: ['الرحمن']);

      final event = seq.advance(_word('الرحيم'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.mismatch);
      expect(seq.pointer, 0);
    });

    test('alamin normalization does not accept unrelated word', () {
      final seq = QuranWordSequencer(expectedNormalized: ['العالمين']);

      final event = seq.advance(_word('المؤمنين'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.mismatch);
      expect(seq.pointer, 0);
    });

    test('extra unrelated word is rejected before next correct word', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل', 'هو']);

      expect(seq.advance(_word('قل'))!.result.type, WordMatchType.match);
      final extra = seq.advance(_word('رب'));
      expect(extra!.result.type, WordMatchType.mismatch);
      expect(seq.pointer, 1);

      final recovered = seq.advance(_word('هو'));
      expect(recovered!.result.type, WordMatchType.match);
      expect(seq.isDone, isTrue);
    });

    test('split prefix followed by unrelated word is rejected', () {
      final seq = QuranWordSequencer(expectedNormalized: ['ياايها']);

      expect(seq.advance(_word('يا')), isNull);
      final event = seq.advance(_word('رب'));

      expect(event!.result.type, WordMatchType.mismatch);
      expect(event.result.receivedWord, 'رب');
      expect(seq.pointer, 0);
    });

    test('auto-advances after maxConsecutiveMismatches', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو'],
        maxConsecutiveMismatches: 2,
      );

      seq.advance(_word('الله')); // mismatch 1
      expect(seq.pointer, 0);
      final event = seq.advance(_word('رب')); // mismatch 2 → auto-advance
      expect(seq.pointer, 1);
      expect(event!.pointer, 1);
    });

    test('correct word after mismatches resets mismatch counter', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو', 'الله'],
        maxConsecutiveMismatches: 3,
      );

      seq.advance(_word('رب')); // mismatch
      seq.advance(_word('قل')); // match — resets counter
      seq.advance(_word('رب')); // mismatch (counter back at 1)
      seq.advance(_word('رب')); // mismatch (2)
      // not yet at 3 — pointer still at 1
      expect(seq.pointer, 1);
    });
  });

  group('QuranWordSequencer — skip', () {
    test('skip advances pointer and returns skip type', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل', 'هو']);
      final event = seq.skip();

      expect(event!.result.type, WordMatchType.skip);
      expect(event.result.expectedIndex, 0);
      expect(seq.pointer, 1);
    });

    test('skip returns null when done', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل']);
      seq.advance(_word('قل'));
      expect(seq.skip(), isNull);
    });
  });

  group('QuranWordSequencer — resetTransientState', () {
    test('preserves pointer while clearing mismatch counter', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو', 'الله'],
        maxConsecutiveMismatches: 3,
      );

      seq.advance(_word('قل')); // match → pointer = 1
      seq.advance(_word('رب')); // mismatch 1
      seq.advance(_word('رب')); // mismatch 2
      seq.resetTransientState();

      expect(seq.pointer, 1); // progress preserved
      // Next correct word matches; the 2 pre-reconnect mismatches don't carry over
      final event = seq.advance(_word('هو'));
      expect(event!.result.type, WordMatchType.match);
      expect(event.pointer, 2);
    });

    test(
      'prevents pre-reconnect mismatch streak from triggering auto-advance',
      () {
        final seq = QuranWordSequencer(
          expectedNormalized: ['قل', 'هو', 'الله'],
          maxConsecutiveMismatches: 3,
        );

        seq.advance(_word('قل')); // match → pointer = 1
        seq.advance(_word('رب')); // mismatch 1 (streak = 1)
        seq.advance(_word('رب')); // mismatch 2 (streak = 2)
        // Network drops here — resetTransientState called on reconnect
        seq.resetTransientState();
        // First word after reconnect is the correct word
        seq.advance(
          _word('رب'),
        ); // mismatch 1 (fresh streak — would be mismatch 3 without reset)
        expect(seq.pointer, 1); // must NOT have auto-advanced
      },
    );

    test(
      'clears split-phrase buffer on reset so split can restart cleanly',
      () {
        final seq = QuranWordSequencer(
          expectedNormalized: ['قل', 'ياايها', 'الكافرون'],
          maxConsecutiveMismatches: 3,
        );

        seq.advance(_word('قل'));
        seq.advance(
          _word('يا'),
        ); // starts split buffer (partial 'يا…'), returns null
        seq.resetTransientState(); // buffer cleared; pointer preserved at 1

        expect(seq.pointer, 1);

        // The split phrase can now complete correctly from scratch.
        expect(seq.advance(_word('يا')), isNull); // restarts buffer
        final event = seq.advance(_word('ايها')); // completes 'ياايها'
        expect(event, isNotNull);
        expect(event!.result.type, WordMatchType.match);
        expect(event.result.expectedIndex, 1);
        expect(seq.pointer, 2);
      },
    );
  });

  group('QuranWordSequencer — reset', () {
    test('reset returns pointer to 0 and clears mismatch count', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو'],
        maxConsecutiveMismatches: 3,
      );

      seq.advance(_word('قل')); // match
      seq.advance(_word('رب')); // mismatch
      seq.reset();

      expect(seq.pointer, 0);
      expect(seq.isDone, isFalse);
      // After reset, first mismatch should not auto-advance
      seq.advance(_word('رب'));
      expect(seq.pointer, 0);
    });
  });

  group('QuranWordSequencer — WordMatchEvent', () {
    test('event pointer is post-advance position on match', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل', 'هو', 'الله']);
      final event = seq.advance(_word('قل'));
      expect(event!.pointer, 1); // after match, pointer moved to 1
    });

    test('isDone flag is true in event when last word matched', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل']);
      final event = seq.advance(_word('قل'));
      expect(event!.isDone, isTrue);
    });

    test('isDone flag is false in event when words remain', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل', 'هو']);
      final event = seq.advance(_word('قل'));
      expect(event!.isDone, isFalse);
    });

    test('lookahead event marks every skipped word before matched word', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو', 'الله', 'احد'],
        lookaheadWords: 3,
      );

      final event = seq.advance(_word('احد'));

      expect(event, isNotNull);
      expect(event!.pointer, 4);
      expect(event.result.type, WordMatchType.match);
      expect(event.result.expectedIndex, 3);
      expect(
        event.additionalResults.map((result) => result.type),
        everyElement(WordMatchType.skip),
      );
      expect(event.additionalResults.map((result) => result.expectedIndex), [
        0,
        1,
        2,
      ]);
      expect(event.isDone, isTrue);
    });
  });

  group('QuranWordSequencer — buildPendingResults', () {
    test('returns pending entries for all unprocessed words', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو', 'الله', 'احد'],
      );
      seq.advance(_word('قل')); // 1 match result

      final results = seq.buildPendingResults([
        WordMatchResult(
          type: WordMatchType.match,
          expectedWord: 'قل',
          expectedIndex: 0,
          receivedWord: 'قل',
        ),
      ]);

      expect(results.length, 4);
      expect(results[0].type, WordMatchType.match);
      expect(results[1].type, WordMatchType.pending);
      expect(results[2].type, WordMatchType.pending);
      expect(results[3].type, WordMatchType.pending);
    });
  });

  group('QuranWordSequencer — huruf muqattaʿat', () {
    test(
      'Al-Baqara 2:1 الٓمٓ — accepts الف لام ميم in sequence and completes',
      () {
        // tokenize expands the compact Uthmani token to 3 spoken-form tokens.
        final seq = QuranWordSequencer(
          expectedNormalized: QuranArabicNormalizer.tokenize('الٓمٓ'),
        );

        expect(seq.advance(_word('الف'))?.result.type, WordMatchType.match);
        expect(seq.isDone, isFalse);
        expect(seq.advance(_word('لام'))?.result.type, WordMatchType.match);
        expect(seq.isDone, isFalse);
        final last = seq.advance(_word('ميم'));
        expect(last?.result.type, WordMatchType.match);
        expect(last?.isDone, isTrue);
        expect(seq.isDone, isTrue);
      },
    );
  });
}
