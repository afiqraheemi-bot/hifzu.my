import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/glyph_position.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/mushaf_page.dart';
import 'package:hifzu_mobile/features/mushaf/domain/models/word_bounding_box.dart';

void main() {
  group('MushafWord', () {
    test('holds all fields correctly', () {
      const word = MushafWord(
        text: 'بِسۡمِ',
        surahNumber: 1,
        ayahNumber: 1,
        wordIndex: 1,
      );
      expect(word.text, 'بِسۡمِ');
      expect(word.surahNumber, 1);
      expect(word.ayahNumber, 1);
      expect(word.wordIndex, 1);
    });

    test('surah-header sentinel uses ayahNumber 0', () {
      const word = MushafWord(
        text: 'سُورَةُ ٱلۡإِخۡلَاصِ',
        surahNumber: 112,
        ayahNumber: 0,
        wordIndex: 1,
      );
      expect(word.ayahNumber, 0);
      expect(word.surahNumber, 112);
    });
  });

  group('MushafLine', () {
    const words = [
      MushafWord(text: 'قُلۡ', surahNumber: 112, ayahNumber: 1, wordIndex: 1),
      MushafWord(text: 'هُوَ', surahNumber: 112, ayahNumber: 1, wordIndex: 2),
      MushafWord(text: 'ٱللَّهُ', surahNumber: 112, ayahNumber: 1, wordIndex: 3),
      MushafWord(text: 'أَحَدٌ', surahNumber: 112, ayahNumber: 1, wordIndex: 4),
    ];

    test('text joins words with a single space', () {
      const line = MushafLine(lineIndex: 0, words: words);
      expect(line.text, 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ');
    });

    test('default type is verse', () {
      const line = MushafLine(lineIndex: 0, words: words);
      expect(line.type, MushafLineType.verse);
    });

    test('accepts explicit line types', () {
      const basmala = MushafLine(
        lineIndex: 0,
        type: MushafLineType.basmala,
        words: [MushafWord(text: 'بِسۡمِ', surahNumber: 1, ayahNumber: 1, wordIndex: 1)],
      );
      expect(basmala.type, MushafLineType.basmala);
    });
  });

  group('MushafPage', () {
    const page = MushafPage(
      pageNumber: 1,
      juzNumber: 1,
      lines: [
        MushafLine(
          lineIndex: 0,
          words: [MushafWord(text: 'ٱلۡحَمۡدُ', surahNumber: 1, ayahNumber: 2, wordIndex: 1)],
        ),
        MushafLine(
          lineIndex: 1,
          words: [MushafWord(text: 'لِلَّهِ', surahNumber: 1, ayahNumber: 2, wordIndex: 2)],
        ),
      ],
    );

    test('lineCount matches lines length', () {
      expect(page.lineCount, 2);
    });

    test('holds page and juz number', () {
      expect(page.pageNumber, 1);
      expect(page.juzNumber, 1);
    });
  });

  group('GlyphPosition', () {
    test('holds geometry and codePoints', () {
      const glyph = GlyphPosition(
        glyphIndex: 0,
        rect: Rect.fromLTWH(10, 20, 30, 40),
        codePoints: 'ق',
      );
      expect(glyph.glyphIndex, 0);
      expect(glyph.rect.left, 10);
      expect(glyph.rect.width, 30);
      expect(glyph.codePoints, 'ق');
    });
  });

  group('WordBoundingBox', () {
    test('defaults to empty glyph list', () {
      const box = WordBoundingBox(
        surahNumber: 1,
        ayahNumber: 2,
        wordIndex: 3,
        rect: Rect.fromLTWH(0, 0, 60, 40),
      );
      expect(box.glyphs, isEmpty);
      expect(box.wordIndex, 3);
    });

    test('accepts explicit glyphs', () {
      const glyphs = [
        GlyphPosition(glyphIndex: 0, rect: Rect.fromLTWH(0, 0, 20, 40), codePoints: 'ق'),
        GlyphPosition(glyphIndex: 1, rect: Rect.fromLTWH(20, 0, 20, 40), codePoints: 'ل'),
      ];
      const box = WordBoundingBox(
        surahNumber: 1,
        ayahNumber: 1,
        wordIndex: 1,
        rect: Rect.fromLTWH(0, 0, 40, 40),
        glyphs: glyphs,
      );
      expect(box.glyphs.length, 2);
      expect(box.glyphs[0].codePoints, 'ق');
    });
  });
}
