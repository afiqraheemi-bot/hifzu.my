import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/services/quran_arabic_normalizer.dart';

void main() {
  group('QuranArabicNormalizer.normalizeForComparison', () {
    test('strips harakat', () {
      expect(QuranArabicNormalizer.normalizeForComparison('قُلْ'), 'قل');
    });

    test('strips Quran annotation marks (U+06D6–U+06ED)', () {
      // ۖ is U+06D6 (waqaf)
      expect(QuranArabicNormalizer.normalizeForComparison('اللهۖ'), 'الله');
    });

    test('strips tatweel (kashida U+0640)', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison('الرَّحۡمَـٰنِ'),
        QuranArabicNormalizer.normalizeForComparison('الرحمن'),
      );
    });

    test('strips superscript alif (U+0670)', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison('ٱلرَّحۡمَٰنِ'),
        QuranArabicNormalizer.normalizeForComparison('الرحمن'),
      );
    });

    test('unifies Alef Wasla (ٱ) to ا', () {
      final withWasla = QuranArabicNormalizer.normalizeForComparison('ٱللَّهِ');
      final withAlef = QuranArabicNormalizer.normalizeForComparison('اللَّهِ');
      expect(withWasla, withAlef);
    });

    test('unifies أ إ آ to ا', () {
      expect(QuranArabicNormalizer.normalizeForComparison('أحد'), 'احد');
      expect(QuranArabicNormalizer.normalizeForComparison('إنا'), 'انا');
      expect(QuranArabicNormalizer.normalizeForComparison('آمنوا'), 'امنوا');
    });

    test('unifies ya-maqsurah (ى) to ي', () {
      expect(QuranArabicNormalizer.normalizeForComparison('هدى'), 'هدي');
    });

    test('normalizes ta-marbuta (ة) to ه', () {
      expect(QuranArabicNormalizer.normalizeForComparison('رحمة'), 'رحمه');
    });

    test('strips Arabic-Indic digits', () {
      expect(QuranArabicNormalizer.normalizeForComparison('﴿١﴾'), '');
    });

    test('removes non-Arabic characters leaving only Arabic letters', () {
      expect(
        QuranArabicNormalizer.normalizeForComparison(
          'قُلۡ هُوَ ٱللَّهُ أَحَدٌ',
        ),
        'قل هو الله احد',
      );
    });

    test('Uthmani basmala normalizes to same form as plain form', () {
      const uthmani = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';
      const plain = 'بسم الله الرحمن الرحيم';
      expect(
        QuranArabicNormalizer.normalizeForComparison(uthmani),
        QuranArabicNormalizer.normalizeForComparison(plain),
      );
    });

    test('empty string returns empty string', () {
      expect(QuranArabicNormalizer.normalizeForComparison(''), '');
    });
  });

  group('QuranArabicNormalizer.tokenize', () {
    test('splits Al-Ikhlas ayah 1 into 4 tokens', () {
      const text = 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ';
      expect(QuranArabicNormalizer.tokenize(text).length, 4);
    });

    test('filters annotation tokens from result', () {
      // ج is a common waqaf annotation that appears mid-text
      const text = 'قُلۡ ج هُوَ';
      final tokens = QuranArabicNormalizer.tokenize(text);
      expect(tokens, isNot(contains('ج')));
      expect(tokens.length, 2);
    });

    test('returns empty list for empty input', () {
      expect(QuranArabicNormalizer.tokenize(''), isEmpty);
    });

    test('returns empty list for whitespace-only input', () {
      expect(QuranArabicNormalizer.tokenize('   '), isEmpty);
    });

    test('preserves word count for Al-Fatihah ayah 1', () {
      const basmala = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';
      expect(QuranArabicNormalizer.tokenize(basmala).length, 4);
    });
  });

  group('QuranArabicNormalizer.isAnnotationToken', () {
    test('identifies ج as annotation', () {
      expect(QuranArabicNormalizer.isAnnotationToken('ج'), isTrue);
    });

    test('identifies م as annotation', () {
      expect(QuranArabicNormalizer.isAnnotationToken('م'), isTrue);
    });

    test('identifies قلى as annotation', () {
      expect(QuranArabicNormalizer.isAnnotationToken('قلى'), isTrue);
    });

    test('does not flag regular Arabic words as annotations', () {
      expect(QuranArabicNormalizer.isAnnotationToken('الله'), isFalse);
      expect(QuranArabicNormalizer.isAnnotationToken('قُلۡ'), isFalse);
    });
  });
}
