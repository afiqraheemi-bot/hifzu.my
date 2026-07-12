import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_word_sequencer.dart';

void main() {
  late _QuranFixture quran;
  late List<_AyahCase> cases;

  setUpAll(() {
    quran = _QuranFixture.load();
    cases = _alphaCases(quran);
  });

  group('Sprint Alpha real-world Quran validation', () {
    test('coverage includes all required recitation surfaces', () {
      expect(cases.length, 40);
      expect(cases.where((c) => c.category == 'Al-Fatihah'), hasLength(7));
      expect(cases.where((c) => c.category == 'Al-Ikhlas'), hasLength(4));
      expect(cases.where((c) => c.category == 'Al-Kafirun'), hasLength(6));
      expect(cases.where((c) => c.category == 'Al-Kawthar'), hasLength(3));
      expect(cases.where((c) => c.category == 'Al-Falaq'), hasLength(5));
      expect(cases.where((c) => c.category == 'An-Nas'), hasLength(6));
      expect(
        cases.where((c) => c.category == 'Opening of Al-Baqarah'),
        hasLength(5),
      );
      expect(cases.where((c) => c.label == 'Ayatul Kursi'), hasLength(1));
      expect(cases.where((c) => c.label == 'Longest ayah'), hasLength(1));
      expect(
        cases.where((c) => c.category == 'Similar-word ayat'),
        hasLength(2),
      );
    });

    test('correct recitation completes every covered ayah', () {
      for (final ayah in cases) {
        final seq = _sequencer(ayah);

        final events = _feed(seq, ayah.spokenWords);

        expect(events, isNotEmpty, reason: ayah.id);
        expect(seq.isDone, isTrue, reason: ayah.id);
        expect(
          events.map((event) => event.result.type),
          everyElement(WordMatchType.match),
          reason: ayah.id,
        );
      }
    });

    test('wrong word is rejected without completing the ayah', () {
      for (final ayah in cases) {
        final seq = _sequencer(ayah);
        final index = _middleIndex(ayah);

        _feed(seq, ayah.spokenWords.take(index));
        final event = seq.advance(_word('غلط'));

        expect(event, isNotNull, reason: ayah.id);
        expect(event!.result.type, WordMatchType.mismatch, reason: ayah.id);
        expect(seq.isDone, isFalse, reason: ayah.id);
      }
    });

    test('missing word either becomes an explicit skip or blocks safely', () {
      final falseNegativeCandidates = <String>[];

      for (final ayah in cases) {
        final seq = _sequencer(ayah);
        final missingIndex = _skippableIndex(ayah);
        final spoken = [
          for (var i = 0; i < ayah.spokenWords.length; i++)
            if (i != missingIndex) ayah.spokenWords[i],
        ];

        _feed(seq, spoken);
        final skipped =
            seq.isDone &&
            seq.pointer == ayah.spokenWords.length &&
            missingIndex < ayah.spokenWords.length;
        final blockedSafely =
            ayah.nonSkippableIndexes.contains(missingIndex) && !seq.isDone;

        if (!skipped && !blockedSafely) {
          falseNegativeCandidates.add('${ayah.id} missingIndex=$missingIndex');
        }

        expect(
          skipped || blockedSafely,
          isTrue,
          reason: '${ayah.id} missingIndex=$missingIndex',
        );
      }

      expect(falseNegativeCandidates, isEmpty);
    });

    test('extra word is rejected and the next correct word recovers', () {
      final falsePositiveCandidates = <String>[];

      for (final ayah in cases) {
        final seq = _sequencer(ayah);
        final index = _middleIndex(ayah);

        _feed(seq, ayah.spokenWords.take(index));
        final extra = seq.advance(_word('زيادة'));
        final recovered = seq.advance(_word(ayah.spokenWords[index]));

        if (extra?.result.type != WordMatchType.mismatch) {
          falsePositiveCandidates.add('${ayah.id} accepted extra word');
        }

        expect(extra?.result.type, WordMatchType.mismatch, reason: ayah.id);
        expect(recovered?.result.type, WordMatchType.match, reason: ayah.id);
        expect(seq.pointer, index + 1, reason: ayah.id);
      }

      expect(falsePositiveCandidates, isEmpty);
    });

    test('repeated word is handled as repeat recovery, not a new error', () {
      for (final ayah in cases.where((c) => c.spokenWords.length >= 2)) {
        final seq = _sequencer(ayah);
        final first = ayah.spokenWords.first;
        final second = ayah.spokenWords[1];

        expect(seq.advance(_word(first))?.result.type, WordMatchType.match);
        final repeated = seq.advance(_word(first));
        final afterRepeat = seq.advance(_word(second));

        expect(repeated?.result.type, WordMatchType.match, reason: ayah.id);
        expect(repeated?.result.expectedIndex, 0, reason: ayah.id);
        expect(afterRepeat?.result.type, WordMatchType.match, reason: ayah.id);
      }
    });

    test('pause keeps progress stable and allows continuation', () {
      for (final ayah in cases) {
        final seq = _sequencer(ayah);
        final split = _middleIndex(ayah);

        _feed(seq, ayah.spokenWords.take(split));
        final pointerBeforePause = seq.pointer;

        seq.resetTransientState();

        expect(seq.pointer, pointerBeforePause, reason: ayah.id);
        _feed(seq, ayah.spokenWords.skip(split));
        expect(seq.isDone, isTrue, reason: ayah.id);
      }
    });

    test('restart from first word rewinds safely and completes', () {
      for (final ayah in cases) {
        final seq = _sequencer(ayah);
        final split = _middleIndex(ayah).clamp(1, ayah.spokenWords.length);

        _feed(seq, ayah.spokenWords.take(split));
        final restart = seq.advance(_word(ayah.spokenWords.first));

        expect(restart?.result.type, WordMatchType.match, reason: ayah.id);
        expect(restart?.result.expectedIndex, 0, reason: ayah.id);
        _feed(seq, ayah.spokenWords.skip(1));
        expect(seq.isDone, isTrue, reason: ayah.id);
      }
    });

    test('slow speech completes when words arrive one by one', () {
      for (final ayah in cases) {
        final seq = _sequencer(ayah);

        for (final word in ayah.spokenWords) {
          final event = seq.advance(_word(word, confidence: 0.91));
          expect(event?.result.type, WordMatchType.match, reason: ayah.id);
        }

        expect(seq.isDone, isTrue, reason: ayah.id);
      }
    });

    test('fast speech completes when words arrive in a tight stream', () {
      for (final ayah in cases) {
        final seq = _sequencer(ayah);
        final events = _feed(seq, ayah.spokenWords, confidence: 0.97);

        expect(events, hasLength(ayah.spokenWords.length), reason: ayah.id);
        expect(seq.isDone, isTrue, reason: ayah.id);
      }
    });

    test(
      'reconnect mid-ayah clears transient state without losing progress',
      () {
        for (final ayah in cases) {
          final seq = _sequencer(ayah);
          final split = _middleIndex(ayah);

          _feed(seq, ayah.spokenWords.take(split));
          seq.advance(_word('غلط'));
          seq.resetTransientState();
          _feed(seq, ayah.spokenWords.skip(split));

          expect(seq.isDone, isTrue, reason: ayah.id);
        }
      },
    );
  });
}

QuranWordSequencer _sequencer(_AyahCase ayah) {
  return QuranWordSequencer(
    expectedNormalized: ayah.spokenWords,
    expectedDisplay: QuranArabicNormalizer.displayTokens(
      ayah.text,
      surahNumber: ayah.surahNumber,
      ayahNumber: ayah.ayahNumber,
    ),
    terminalWordIndexes: {ayah.spokenWords.length - 1},
    nonSkippableIndexes: ayah.nonSkippableIndexes,
  );
}

List<WordMatchEvent> _feed(
  QuranWordSequencer seq,
  Iterable<String> words, {
  double confidence = 0.94,
}) {
  final events = <WordMatchEvent>[];
  for (final word in words) {
    final event = seq.advance(_word(word, confidence: confidence));
    if (event != null) {
      events.add(event);
    }
  }
  return events;
}

LiveTranscriptWord _word(String text, {double confidence = 0.94}) {
  return LiveTranscriptWord(
    text: text,
    normalizedText: QuranArabicNormalizer.normalizeForComparison(text),
    confidence: confidence,
    isFinal: true,
  );
}

int _middleIndex(_AyahCase ayah) => ayah.spokenWords.length <= 2
    ? ayah.spokenWords.length - 1
    : ayah.spokenWords.length ~/ 2;

int _skippableIndex(_AyahCase ayah) {
  for (var i = 0; i < ayah.spokenWords.length - 1; i++) {
    if (!ayah.nonSkippableIndexes.contains(i)) return i;
  }
  return 0;
}

List<_AyahCase> _alphaCases(_QuranFixture quran) {
  return [
    for (var ayah = 1; ayah <= 7; ayah++)
      quran.caseFor(1, ayah, category: 'Al-Fatihah'),
    for (var ayah = 1; ayah <= 4; ayah++)
      quran.caseFor(112, ayah, category: 'Al-Ikhlas'),
    for (var ayah = 1; ayah <= 6; ayah++)
      quran.caseFor(109, ayah, category: 'Al-Kafirun'),
    for (var ayah = 1; ayah <= 3; ayah++)
      quran.caseFor(108, ayah, category: 'Al-Kawthar'),
    for (var ayah = 1; ayah <= 5; ayah++)
      quran.caseFor(113, ayah, category: 'Al-Falaq'),
    for (var ayah = 1; ayah <= 6; ayah++)
      quran.caseFor(114, ayah, category: 'An-Nas'),
    for (var ayah = 1; ayah <= 5; ayah++)
      quran.caseFor(2, ayah, category: 'Opening of Al-Baqarah'),
    quran.caseFor(2, 255, category: 'Al-Baqarah', label: 'Ayatul Kursi'),
    quran.caseFor(2, 282, category: 'Al-Baqarah', label: 'Longest ayah'),
    quran.caseFor(67, 3, category: 'Similar-word ayat'),
    quran.caseFor(67, 4, category: 'Similar-word ayat'),
  ];
}

class _QuranFixture {
  const _QuranFixture(this._ayahs);

  final Map<String, String> _ayahs;

  static _QuranFixture load() {
    final file = File('../database/seeders/data/quran.json');
    final data = jsonDecode(file.readAsStringSync()) as List<dynamic>;
    final ayahs = <String, String>{};

    for (final surah in data.cast<Map<String, dynamic>>()) {
      final surahNumber = surah['surah_number'] as int;
      for (final ayah
          in (surah['ayahs'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        final ayahNumber = ayah['ayah_number'] as int;
        ayahs['$surahNumber:$ayahNumber'] = ayah['text_uthmani'] as String;
      }
    }

    return _QuranFixture(ayahs);
  }

  _AyahCase caseFor(
    int surahNumber,
    int ayahNumber, {
    required String category,
    String? label,
  }) {
    final text = _ayahs['$surahNumber:$ayahNumber'];
    if (text == null) {
      throw StateError('Missing Quran fixture for $surahNumber:$ayahNumber');
    }
    final spokenWords = QuranArabicNormalizer.tokenize(
      text,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
    return _AyahCase(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      category: category,
      label: label,
      text: text,
      spokenWords: spokenWords,
      nonSkippableIndexes: QuranArabicNormalizer.muqattaatTokenIndexes(
        text,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      ),
    );
  }
}

class _AyahCase {
  const _AyahCase({
    required this.surahNumber,
    required this.ayahNumber,
    required this.category,
    required this.label,
    required this.text,
    required this.spokenWords,
    required this.nonSkippableIndexes,
  });

  final int surahNumber;
  final int ayahNumber;
  final String category;
  final String? label;
  final String text;
  final List<String> spokenWords;
  final Set<int> nonSkippableIndexes;

  String get id => '$category $surahNumber:$ayahNumber';
}
