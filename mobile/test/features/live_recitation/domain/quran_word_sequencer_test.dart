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

LiveTranscriptWord _spokenWord(String text, {double? confidence}) {
  return LiveTranscriptWord(
    text: text,
    normalizedText: QuranArabicNormalizer.normalizeForComparison(text),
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

    test('matches lexical dagger-alef waw words without corrupting waw', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'ٱلصَّلَوٰةَ ٱلزَّكَوٰةَ ٱلْحَيَوٰةَ أَزْوَٰجٌ أَمْوَٰلَهُمْ أَبْوَٰبٍ وَٰحِدَةًۭ',
        ),
      );

      for (final word in [
        'الصلاة',
        'الزكاة',
        'الحياة',
        'ازواج',
        'اموالهم',
        'ابواب',
        'واحدة',
      ]) {
        final event = seq.advance(_spokenWord(word));
        expect(
          event?.result.type,
          WordMatchType.match,
          reason:
              '$word normalized=${QuranArabicNormalizer.normalizeForComparison(word)} '
              'expected=${seq.currentExpected}',
        );
      }

      expect(seq.isDone, isTrue);
    });

    test('rejects corrupted dagger-alef waw normal word', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize('أَزْوَٰجٌ'),
      );

      final event = seq.advance(_word('ازاج'));

      expect(event?.result.type, WordMatchType.mismatch);
      expect(seq.pointer, 0);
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

    test('marks explicit wrong harakat as mismatch when skeleton matches', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize('عَلِمَ'),
        expectedDisplay: QuranArabicNormalizer.displayTokens('عَلِمَ'),
      );

      final event = seq.advance(_spokenWord('عَلَمَ'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.mismatch);
      expect(event.matchSource, 'harakat');
      expect(event.result.receivedWord, 'عَلَمَ');
      expect(seq.pointer, 0);
    });

    test('does not guess harakat errors when STT omits baris', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize('عَلِمَ'),
        expectedDisplay: QuranArabicNormalizer.displayTokens('عَلِمَ'),
      );

      final event = seq.advance(_spokenWord('علم'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.match);
      expect(event.matchSource, 'exact');
      expect(seq.isDone, isTrue);
    });

    test(
      'flags low-confidence consonant-only match on vowel-sensitive word',
      () {
        final seq = QuranWordSequencer(
          expectedNormalized: QuranArabicNormalizer.tokenize('عَلِمَ'),
          expectedDisplay: QuranArabicNormalizer.displayTokens('عَلِمَ'),
        );

        final event = seq.advance(_spokenWord('علم', confidence: 0.68));

        expect(event, isNotNull);
        expect(event!.result.type, WordMatchType.mismatch);
        expect(event.matchSource, 'harakat_uncertain');
        expect(seq.pointer, 0);
      },
    );

    test('keeps high-confidence consonant-only match accepted', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize('عَلِمَ'),
        expectedDisplay: QuranArabicNormalizer.displayTokens('عَلِمَ'),
      );

      final event = seq.advance(_spokenWord('علم', confidence: 0.94));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.match);
      expect(event.matchSource, 'exact');
      expect(seq.isDone, isTrue);
    });

    test('accepts Al-Kafirun 109:4 abadtum spoken harakat form', () {
      final target = 'وَلَآ أَنَا۠ عَابِدٌۭ مَّا عَبَدتُّمْ';
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(target),
        expectedDisplay: QuranArabicNormalizer.displayTokens(target),
      );

      for (final word in ['ولا', 'انا', 'عابد', 'ما']) {
        expect(
          seq.advance(_spokenWord(word))?.result.type,
          WordMatchType.match,
          reason: 'word=$word',
        );
      }

      final event = seq.advance(_spokenWord('عَبَدْتُمْ'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.match);
      expect(event.result.expectedWord, 'عبدتم');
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

    test('Al-Mulk ayah 1 matches spoken forms with small dagger alif', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'تَبَـٰرَكَ ٱلَّذِي بِيَدِهِ ٱلْمُلْكُ وَهُوَ عَلَىٰ كُلِّ '
          'شَيْءٍ قَدِيرٌ ٱلَّذِي خَلَقَ ٱلْمَوْتَ وَٱلْحَيَوٰةَ',
        ),
      );

      final spokenWords = [
        'تبارك',
        'الذي',
        'بيده',
        'الملك',
        'وهو',
        'على',
        'كل',
        'شيء',
        'قدير',
        'الذي',
        'خلق',
        'الموت',
        'والحياة',
      ];

      for (final word in spokenWords) {
        final event = seq.advance(_spokenWord(word));
        expect(event, isNotNull, reason: 'word=$word');
        expect(event!.result.type, WordMatchType.match, reason: 'word=$word');
      }
      expect(seq.isDone, isTrue);
    });

    test(
      'accepts waqf form when final wasl article is attached to prior word',
      () {
        final seq = QuranWordSequencer(
          expectedNormalized: QuranArabicNormalizer.tokenize(
            'إِنَّ شَانِئَكَ هُوَ ٱلْأَبْتَرُ',
          ),
        );

        for (final word in ['ان', 'شانيك', 'هو']) {
          expect(
            seq.advance(_spokenWord(word))?.result.type,
            WordMatchType.match,
          );
        }

        final finalWord = seq.advance(_spokenWord('ابتر'));

        expect(finalWord, isNotNull);
        expect(finalWord!.result.type, WordMatchType.match);
        expect(finalWord.result.expectedWord, 'الابتر');
        expect(seq.isDone, isTrue);
      },
    );

    test('accepts final word when STT keeps only lam from wasl article', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'إِنَّ شَانِئَكَ هُوَ ٱلْأَبْتَرُ',
        ),
      );

      for (final word in ['ان', 'شانيك', 'هو']) {
        expect(
          seq.advance(_spokenWord(word))?.result.type,
          WordMatchType.match,
        );
      }

      final finalWord = seq.advance(_spokenWord('لابتر'));

      expect(finalWord, isNotNull);
      expect(finalWord!.result.type, WordMatchType.match);
      expect(seq.isDone, isTrue);
    });

    test('accepts Al-Kawthar final waqf without final fathah sound', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ',
        ),
      );

      for (final word in ['انا', 'اعطيناك']) {
        expect(
          seq.advance(_spokenWord(word))?.result.type,
          WordMatchType.match,
        );
      }

      final finalWord = seq.advance(_spokenWord('كوثر'));

      expect(finalWord, isNotNull);
      expect(finalWord!.result.type, WordMatchType.match);
      expect(finalWord.result.expectedWord, 'الكوثر');
      expect(seq.isDone, isTrue);
    });

    test('accepts terminal STT vowel artifact for Al-Kawthar', () {
      for (final variant in ['الكوثرا', 'كوثرا', 'كوثره']) {
        final seq = QuranWordSequencer(
          expectedNormalized: QuranArabicNormalizer.tokenize(
            'إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ',
          ),
        );

        for (final word in ['انا', 'اعطيناك']) {
          expect(
            seq.advance(_spokenWord(word))?.result.type,
            WordMatchType.match,
            reason: 'variant=$variant word=$word',
          );
        }

        final finalWord = seq.advance(_spokenWord(variant));

        expect(finalWord, isNotNull, reason: 'variant=$variant');
        expect(
          finalWord!.result.type,
          WordMatchType.match,
          reason: 'variant=$variant',
        );
        expect(seq.isDone, isTrue, reason: 'variant=$variant');
      }
    });

    test('accepts waqf article form at configured ayah boundaries', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'إِنَّ شَانِئَكَ هُوَ ٱلْأَبْتَرُ قُلْ هُوَ ٱللَّهُ أَحَدٌ',
        ),
        terminalWordIndexes: {3, 7},
      );

      for (final word in ['ان', 'شانيك', 'هو']) {
        expect(
          seq.advance(_spokenWord(word))?.result.type,
          WordMatchType.match,
        );
      }
      expect(
        seq.advance(_spokenWord('ابتر'))?.result.type,
        WordMatchType.match,
      );
      for (final word in ['قل', 'هو', 'الله', 'احد']) {
        expect(
          seq.advance(_spokenWord(word))?.result.type,
          WordMatchType.match,
        );
      }
      expect(seq.isDone, isTrue);
    });

    test('does not drop alif-lam article from non-final words', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
        ),
      );

      final event = seq.advance(_spokenWord('رحمن'));

      expect(event, isNotNull);
      expect(event!.result.type, WordMatchType.mismatch);
      expect(seq.pointer, 0);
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

  group('QuranWordSequencer — repeated recitation recovery', () {
    test('rewinds when user repeats a previously matched word', () {
      final seq = QuranWordSequencer(
        expectedNormalized: ['قل', 'هو', 'الله', 'احد'],
      );

      expect(seq.advance(_word('قل'))?.result.type, WordMatchType.match);
      expect(seq.advance(_word('هو'))?.result.type, WordMatchType.match);
      expect(seq.pointer, 2);

      final repeated = seq.advance(_word('قل'));

      expect(repeated, isNotNull);
      expect(repeated!.result.type, WordMatchType.match);
      expect(repeated.result.expectedIndex, 0);
      expect(repeated.pointer, 1);
      expect(
        repeated.additionalResults.map((result) => result.type),
        everyElement(WordMatchType.pending),
      );
      expect(repeated.additionalResults.map((result) => result.expectedIndex), [
        1,
        2,
        3,
      ]);

      expect(seq.advance(_word('هو'))?.pointer, 2);
      expect(seq.advance(_word('الله'))?.pointer, 3);
      expect(seq.advance(_word('احد'))?.isDone, isTrue);
    });

    test('repeat of the immediate previous word does not become mismatch', () {
      final seq = QuranWordSequencer(expectedNormalized: ['قل', 'هو', 'الله']);

      expect(seq.advance(_word('قل'))?.result.type, WordMatchType.match);
      final repeated = seq.advance(_word('قل'));

      expect(repeated, isNotNull);
      expect(repeated!.result.type, WordMatchType.match);
      expect(repeated.result.expectedIndex, 0);
      expect(repeated.pointer, 1);
      expect(seq.advance(_word('هو'))?.pointer, 2);
    });

    test(
      'does not deep rewind short common words outside immediate window',
      () {
        final seq = QuranWordSequencer(
          expectedNormalized: [
            'الف',
            'من',
            'تاء',
            'ثاء',
            'جيم',
            'حاء',
            'خاء',
            'دال',
            'ذال',
            'راء',
            'زاي',
          ],
        );

        for (final word in [
          'الف',
          'من',
          'تاء',
          'ثاء',
          'جيم',
          'حاء',
          'خاء',
          'دال',
          'ذال',
          'راء',
        ]) {
          expect(seq.advance(_word(word))?.result.type, WordMatchType.match);
        }
        expect(seq.pointer, 10);

        final oldRepeat = seq.advance(_word('من'));

        expect(oldRepeat, isNotNull);
        expect(oldRepeat!.result.type, WordMatchType.mismatch);
        expect(oldRepeat.pointer, 10);
      },
    );

    test('deep rewinds on distinctive repeated line anchor', () {
      final seq = QuranWordSequencer(
        expectedNormalized: [
          'فارجع',
          'البصر',
          'هل',
          'تري',
          'من',
          'فطور',
          'ثم',
          'ارجع',
          'البصر',
          'كرتين',
          'ينقلب',
          'اليك',
          'البصر',
          'خاسيا',
          'وهو',
          'حسير',
          'ولقد',
          'زينا',
          'السماء',
        ],
      );

      for (final word in [
        'فارجع',
        'البصر',
        'هل',
        'تري',
        'من',
        'فطور',
        'ثم',
        'ارجع',
        'البصر',
        'كرتين',
        'ينقلب',
        'اليك',
        'البصر',
        'خاسيا',
        'وهو',
        'حسير',
      ]) {
        expect(seq.advance(_word(word))?.result.type, WordMatchType.match);
      }
      expect(seq.pointer, 16);

      final repeated = seq.advance(_word('فارجع'));

      expect(repeated, isNotNull);
      expect(repeated!.result.type, WordMatchType.match);
      expect(repeated.result.expectedIndex, 0);
      expect(repeated.pointer, 1);
      expect(
        repeated.additionalResults.map((result) => result.type),
        everyElement(WordMatchType.pending),
      );
    });

    test(
      'detects full ayah restart from first word outside lookbehind window',
      () {
        final seq = QuranWordSequencer(
          expectedNormalized: [
            'تبارك',
            'الذي',
            'بيده',
            'الملك',
            'وهو',
            'علي',
            'كل',
            'شيء',
            'قدير',
            'الذي',
          ],
          lookbehindWords: 3,
        );

        for (final word in [
          'تبارك',
          'الذي',
          'بيده',
          'الملك',
          'وهو',
          'علي',
          'كل',
        ]) {
          expect(seq.advance(_word(word))?.result.type, WordMatchType.match);
        }
        expect(seq.pointer, 7);

        final restart = seq.advance(_word('تبارك'));

        expect(restart, isNotNull);
        expect(restart!.result.type, WordMatchType.match);
        expect(restart.result.expectedIndex, 0);
        expect(restart.pointer, 1);
        expect(
          restart.additionalResults.map((result) => result.expectedIndex),
          [1, 2, 3, 4, 5, 6, 7, 8, 9],
        );
        expect(
          restart.additionalResults.map((result) => result.type),
          everyElement(WordMatchType.pending),
        );
      },
    );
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

  group('QuranWordSequencer — huruf muqattaʿat', () {
    test(
      'Al-Baqara 2:1 الٓمٓ — accepts الف لام ميم in sequence and completes',
      () {
        // tokenize expands the compact Uthmani token to 3 spoken-form tokens.
        final seq = QuranWordSequencer(
          expectedNormalized: QuranArabicNormalizer.tokenize(
            'الٓمٓ',
            surahNumber: 2,
            ayahNumber: 1,
          ),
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

    test('wrong muqattaʿat letter order is rejected', () {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          'يسٓ',
          surahNumber: 36,
          ayahNumber: 1,
        ),
        nonSkippableIndexes: QuranArabicNormalizer.muqattaatTokenIndexes(
          'يسٓ',
          surahNumber: 36,
          ayahNumber: 1,
        ),
      );

      final event = seq.advance(_word('سين'));

      expect(event?.result.type, WordMatchType.mismatch);
      expect(seq.pointer, 0);
    });
  });
}
