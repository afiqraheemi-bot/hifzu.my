import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/mushaf/data/prototype/juz_amma_prototype_data.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/mushaf_page.dart';

void main() {
  group('JuzAmmaPrototypeData', () {
    test('provides exactly 3 prototype pages', () {
      expect(JuzAmmaPrototypeData.pages.length, 3);
    });

    group('page 1 — Al-Fatihah', () {
      final page = JuzAmmaPrototypeData.pages[0];

      test('is page 1 of juz 1', () {
        expect(page.pageNumber, 1);
        expect(page.juzNumber, 1);
      });

      test('has 8 lines', () {
        expect(page.lineCount, 8);
      });

      test('first line is basmala', () {
        expect(page.lines.first.type, MushafLineType.basmala);
      });

      test('basmala line has 4 words', () {
        expect(page.lines.first.words.length, 4);
      });

      test('basmala text is Uthmani form', () {
        expect(page.lines.first.text, contains('ٱللَّهِ'));
        expect(page.lines.first.text, contains('ٱلرَّحۡمَٰنِ'));
        expect(page.lines.first.text, contains('ٱلرَّحِيمِ'));
      });

      test('all lines have surahNumber 1', () {
        for (final line in page.lines) {
          for (final word in line.words) {
            expect(word.surahNumber, 1, reason: 'All words should be from surah 1');
          }
        }
      });

      test('word indices are 1-based within each ayah', () {
        // Group words by (surahNumber, ayahNumber) and verify indices are
        // sequential starting at 1.  continuedVerse lines continue the index
        // from where the previous line left off — they do NOT restart at 1.
        final allWords = page.lines.expand((l) => l.words).toList();
        final byAyah = <int, List<int>>{};
        for (final word in allWords) {
          if (word.ayahNumber == 0) continue; // skip surah-header sentinels
          byAyah.putIfAbsent(word.ayahNumber, () => []).add(word.wordIndex);
        }
        for (final entry in byAyah.entries) {
          final indices = entry.value;
          expect(
            indices.first,
            1,
            reason: 'First word of ayah ${entry.key} should have wordIndex 1',
          );
          for (var i = 1; i < indices.length; i++) {
            expect(
              indices[i],
              indices[i - 1] + 1,
              reason: 'wordIndex should be sequential in ayah ${entry.key}',
            );
          }
        }
      });

      test('no word text is empty', () {
        for (final line in page.lines) {
          for (final word in line.words) {
            expect(word.text.isNotEmpty, isTrue);
          }
        }
      });

      test('ayah 7 spans two lines (verse + continuedVerse)', () {
        final verseLines = page.lines
            .where((l) => l.words.any((w) => w.ayahNumber == 7))
            .toList();
        expect(verseLines.length, 2);
        expect(verseLines.first.type, MushafLineType.verse);
        expect(verseLines.last.type, MushafLineType.continuedVerse);
      });
    });

    group('page 2 — Al-Ikhlas + Al-Falaq', () {
      final page = JuzAmmaPrototypeData.pages[1];

      test('is page 2 of juz 30', () {
        expect(page.pageNumber, 2);
        expect(page.juzNumber, 30);
      });

      test('contains lines from both surah 112 and surah 113', () {
        final surahNumbers = page.lines
            .expand((l) => l.words)
            .map((w) => w.surahNumber)
            .toSet();
        expect(surahNumbers, containsAll([112, 113]));
      });

      test('surah headers are present for both surahs', () {
        final headers = page.lines
            .where((l) => l.type == MushafLineType.surahHeader)
            .toList();
        expect(headers.length, 2);
      });

      test('basmalas are present for both surahs', () {
        final basmalas = page.lines
            .where((l) => l.type == MushafLineType.basmala)
            .toList();
        expect(basmalas.length, 2);
      });

      test('Al-Ikhlas ayah 1 text contains expected words', () {
        final ikhlas1 = page.lines.firstWhere(
          (l) => l.words.any((w) => w.surahNumber == 112 && w.ayahNumber == 1),
        );
        expect(ikhlas1.text, contains('قُلۡ'));
        expect(ikhlas1.text, contains('ٱللَّهُ'));
        expect(ikhlas1.text, contains('أَحَدٌ'));
      });
    });

    group('page 3 — An-Nas', () {
      final page = JuzAmmaPrototypeData.pages[2];

      test('is page 3 of juz 30', () {
        expect(page.pageNumber, 3);
        expect(page.juzNumber, 30);
      });

      test('all verse words are from surah 114', () {
        for (final line in page.lines) {
          if (line.type == MushafLineType.verse ||
              line.type == MushafLineType.continuedVerse) {
            for (final word in line.words) {
              expect(word.surahNumber, 114);
            }
          }
        }
      });

      test('has 6 verse lines covering 6 ayahs', () {
        final ayahNumbers = page.lines
            .expand((l) => l.words)
            .where((w) => w.ayahNumber > 0)
            .map((w) => w.ayahNumber)
            .toSet();
        expect(ayahNumbers.length, 6);
        expect(ayahNumbers, containsAll([1, 2, 3, 4, 5, 6]));
      });
    });

    test('all words across all pages have non-empty text', () {
      for (final page in JuzAmmaPrototypeData.pages) {
        for (final line in page.lines) {
          for (final word in line.words) {
            expect(
              word.text.isNotEmpty,
              isTrue,
              reason: 'Empty word on page ${page.pageNumber} '
                  'line ${line.lineIndex} wordIndex ${word.wordIndex}',
            );
          }
        }
      }
    });
  });
}
