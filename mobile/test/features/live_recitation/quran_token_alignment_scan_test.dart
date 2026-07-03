// Full-corpus alignment scan: verifies that the Live Recitation display
// tokenizer produces the same word COUNT as QuranArabicNormalizer.tokenize
// for every ayah in the Quran database (6,236 ayat).
//
// A mismatch means LiveWordDisplay would receive words.length != matchResults.length,
// which triggers the assertion failure that was the RC blocker.
//
// Run with: flutter test test/features/live_recitation/quran_token_alignment_scan_test.dart

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';

// Mirror of LiveRecitationPage._displayTokens after the alignment fix.
// Must stay in sync with the production implementation.
List<String> _displayTokens(String text) {
  return text
      .split(RegExp(r'\s+'))
      .where((word) {
        final trimmed = word.trim();
        return trimmed.isNotEmpty &&
            !QuranArabicNormalizer.isDisplayOnlyToken(trimmed);
      })
      .toList(growable: false);
}

void main() {
  group('Quran token alignment scan — all 6,236 ayat', () {
    late List<dynamic> quranData;

    setUpAll(() {
      final jsonFile = File(
        '${Directory.current.path}/../database/seeders/data/quran.json',
      );
      if (!jsonFile.existsSync()) {
        throw StateError(
          'quran.json not found at ${jsonFile.path}. '
          'Run flutter test from the mobile/ directory.',
        );
      }
      quranData = jsonDecode(jsonFile.readAsStringSync()) as List<dynamic>;
    });

    test('all ayat have matching display and normalized token counts', () {
      final mismatches = <String>[];
      var totalAyat = 0;

      for (final surahRaw in quranData) {
        final surah = surahRaw as Map<String, dynamic>;
        final surahNum = surah['surah_number'] as int;
        final ayahs = surah['ayahs'] as List<dynamic>;

        for (final ayahRaw in ayahs) {
          final ayah = ayahRaw as Map<String, dynamic>;
          final ayahNum = ayah['ayah_number'] as int;
          final text = ayah['text_uthmani'] as String;

          totalAyat++;

          final displayCount = _displayTokens(text).length;
          final normalizedCount = QuranArabicNormalizer.tokenize(text).length;

          if (displayCount != normalizedCount) {
            mismatches.add(
              '$surahNum:$ayahNum — display=$displayCount normalized=$normalizedCount',
            );
          }
        }
      }

      expect(totalAyat, 6236, reason: 'Should scan all 6,236 ayat');

      expect(
        mismatches,
        isEmpty,
        reason:
            '${mismatches.length} token count mismatches found:\n'
            '${mismatches.take(20).join('\n')}'
            '${mismatches.length > 20 ? '\n...and ${mismatches.length - 20} more' : ''}',
      );
    });
  });
}
