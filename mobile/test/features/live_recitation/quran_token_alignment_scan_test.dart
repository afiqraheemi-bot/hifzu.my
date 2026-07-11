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
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';

const _expectedAyahCounts = [
  7,
  286,
  200,
  176,
  120,
  165,
  206,
  75,
  129,
  109,
  123,
  111,
  43,
  52,
  99,
  128,
  111,
  110,
  98,
  135,
  112,
  78,
  118,
  64,
  77,
  227,
  93,
  88,
  69,
  60,
  34,
  30,
  73,
  54,
  45,
  83,
  182,
  88,
  75,
  85,
  54,
  53,
  89,
  59,
  37,
  35,
  38,
  29,
  18,
  45,
  60,
  49,
  62,
  55,
  78,
  96,
  29,
  22,
  24,
  13,
  14,
  11,
  11,
  18,
  12,
  12,
  30,
  52,
  52,
  44,
  28,
  28,
  20,
  56,
  40,
  31,
  50,
  40,
  46,
  42,
  29,
  19,
  36,
  25,
  22,
  17,
  19,
  26,
  30,
  20,
  15,
  21,
  11,
  8,
  8,
  19,
  5,
  8,
  8,
  11,
  11,
  8,
  3,
  9,
  5,
  4,
  7,
  3,
  6,
  3,
  5,
  4,
  5,
  6,
];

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

    test('quran.json keeps canonical structure and clean Uthmani text', () {
      final issues = <String>[];
      final globalNumbers = <int>[];
      var totalAyat = 0;

      if (quranData.length != 114) {
        issues.add('surah count ${quranData.length} != 114');
      }

      for (var surahIndex = 0; surahIndex < quranData.length; surahIndex++) {
        final surah = quranData[surahIndex] as Map<String, dynamic>;
        final surahNumber = surah['surah_number'] as int;
        final expectedSurahNumber = surahIndex + 1;
        final expectedAyahCount = _expectedAyahCounts[surahIndex];
        final ayahs = surah['ayahs'] as List<dynamic>;

        if (surahNumber != expectedSurahNumber) {
          issues.add(
            'surah index $expectedSurahNumber has number $surahNumber',
          );
        }
        if (surah['ayah_count'] != expectedAyahCount) {
          issues.add(
            '$surahNumber metadata ayah_count ${surah['ayah_count']} '
            '!= $expectedAyahCount',
          );
        }
        if (ayahs.length != expectedAyahCount) {
          issues.add(
            '$surahNumber ayah list length ${ayahs.length} '
            '!= $expectedAyahCount',
          );
        }

        for (var ayahIndex = 0; ayahIndex < ayahs.length; ayahIndex++) {
          final ayah = ayahs[ayahIndex] as Map<String, dynamic>;
          final ayahNumber = ayah['ayah_number'] as int;
          final expectedAyahNumber = ayahIndex + 1;
          final ref = '$surahNumber:$expectedAyahNumber';
          final text = ayah['text_uthmani'] as String;

          totalAyat++;
          globalNumbers.add(ayah['global_number'] as int);

          if (ayahNumber != expectedAyahNumber) {
            issues.add('$ref has ayah_number $ayahNumber');
          }
          if (text.isEmpty || text.trim() != text) {
            issues.add('$ref has empty or padded text');
          }
          if (text.contains(RegExp(r'\s{2,}|[\n\r\t]'))) {
            issues.add('$ref has duplicate/control whitespace');
          }
          for (final codePoint in text.runes) {
            if (codePoint == 0x20) continue;
            final isArabicBlock =
                (codePoint >= 0x0600 && codePoint <= 0x06ff) ||
                (codePoint >= 0x0750 && codePoint <= 0x077f) ||
                (codePoint >= 0x08a0 && codePoint <= 0x08ff);
            if (!isArabicBlock) {
              issues.add(
                '$ref has non-Arabic-block char U+${codePoint.toRadixString(16)}',
              );
            }
          }
        }
      }

      expect(totalAyat, 6236);
      expect(
        globalNumbers,
        List<int>.generate(6236, (index) => index + 1),
        reason: 'global_number must remain continuous from 1 to 6236',
      );
      expect(
        issues.take(math.min(issues.length, 30)).toList(),
        isEmpty,
        reason:
            '${issues.length} Quran data integrity issues found:\n'
            '${issues.take(30).join('\n')}',
      );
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

          final displayCount = QuranArabicNormalizer.displayTokens(
            text,
            surahNumber: surahNum,
            ayahNumber: ayahNum,
          ).length;
          final normalizedCount = QuranArabicNormalizer.tokenize(
            text,
            surahNumber: surahNum,
            ayahNumber: ayahNum,
          ).length;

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
