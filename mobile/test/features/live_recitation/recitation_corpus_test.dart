import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_transcript_word.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/word_match_result.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_word_sequencer.dart';

void main() {
  late Map<String, dynamic> corpus;

  setUpAll(() {
    corpus = _loadCorpus();
  });

  test('shared corpus normalization pairs match', () {
    final pairs = corpus['normalization_pairs'] as List<dynamic>;
    for (final pair in pairs.cast<Map<String, dynamic>>()) {
      expect(
        QuranArabicNormalizer.normalizeForComparison(
          pair['expected'] as String,
        ),
        QuranArabicNormalizer.normalizeForComparison(pair['spoken'] as String),
        reason: pair['label'] as String,
      );
    }
  });

  test('shared corpus live sequences complete', () {
    final sequences = corpus['live_sequences'] as List<dynamic>;
    for (final sequence in sequences.cast<Map<String, dynamic>>()) {
      final seq = QuranWordSequencer(
        expectedNormalized: QuranArabicNormalizer.tokenize(
          sequence['target'] as String,
        ),
      );
      final words = (sequence['spoken_words'] as List<dynamic>).cast<String>();

      for (final word in words) {
        final event = seq.advance(_spokenWord(word));
        expect(event, isNotNull, reason: '${sequence['label']} word=$word');
        expect(
          event!.result.type,
          WordMatchType.match,
          reason: '${sequence['label']} word=$word',
        );
      }
      expect(seq.isDone, isTrue, reason: sequence['label'] as String);
    }
  });
}

Map<String, dynamic> _loadCorpus() {
  final file = File('../tests/Fixtures/recitation_corpus.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

LiveTranscriptWord _spokenWord(String text) {
  return LiveTranscriptWord(
    text: text,
    normalizedText: QuranArabicNormalizer.normalizeForComparison(text),
    isFinal: true,
  );
}
