import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/core/widgets/quran_typography_test_fixture.dart';

// ── Test constants ─────────────────────────────────────────────────────────

// Samples chosen for combined-mark density: each contains superscript alif
// (U+0670), maddah (U+0653), or multiple stacked harakāt that exercise the
// GPOS mark-positioning paths in Scheherazade New.
const _alKafirun1 = 'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ';
const _alKafirun1Cto = 'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ';
const _ulaika = 'أُولَـٰئِكَ عَلَىٰ هُدًى';
const _rahmaan = 'الرَّحْمَـٰنِ الرَّحِيمِ';
const _malikYawm = 'مَالِكِ يَوْمِ الدِّينِ';
const _falaqDense = 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ';
const _kawtharDense = 'إِنَّآ أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ';

// ── Helpers ────────────────────────────────────────────────────────────────

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

// Pumps a Text widget with [style] and returns the rendered widget.
Future<Text> _pumpText(
  WidgetTester tester,
  String text,
  TextStyle style,
) async {
  await tester.pumpWidget(_wrap(Text(text, style: style)));
  await tester.pump();
  return tester.widget<Text>(
    find.byWidgetPredicate((w) => w is Text && w.data == text),
  );
}

// ── Tests ──────────────────────────────────────────────────────────────────

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ── Font family & fallback ───────────────────────────────────────────────

  group('QuranText — font family', () {
    testWidgets('uses local ScheherazadeNew as primary font family', (
      tester,
    ) async {
      final t = await _pumpText(tester, 'test', QuranText.style());
      expect(
        t.style?.fontFamily,
        equals('ScheherazadeNew'),
        reason:
            'Primary font must be Scheherazade New, not a Poppins or system fallback',
      );
    });

    testWidgets('preview size also uses Scheherazade New font family', (
      tester,
    ) async {
      final t = await _pumpText(
        tester,
        'test',
        QuranText.style(size: QuranTextSize.preview),
      );
      expect(t.style?.fontFamily, equals('ScheherazadeNew'));
    });

    testWidgets('surahTitle uses Scheherazade New font family', (tester) async {
      final t = await _pumpText(tester, 'سورة', HifzuTypography.surahTitle());
      expect(t.style?.fontFamily, equals('ScheherazadeNew'));
    });

    testWidgets('ayahInline uses Scheherazade New font family', (tester) async {
      final t = await _pumpText(tester, 'بسم', HifzuTypography.ayahInline());
      expect(t.style?.fontFamily, equals('ScheherazadeNew'));
    });

    testWidgets('Quran styles do not use GoogleFonts generated family names', (
      tester,
    ) async {
      final t = await _pumpText(tester, 'test', QuranText.style());
      expect(t.style?.fontFamily, isNot(contains('_regular')));
      expect(t.style?.fontFamily, isNot(contains('google')));
    });

    testWidgets('does not attach fallback fonts to Quran styles', (
      tester,
    ) async {
      final t = await _pumpText(tester, 'test', QuranText.style());
      expect(
        t.style?.fontFamilyFallback,
        isNull,
        reason:
            'QuranText must use the bundled ScheherazadeNew font only; fallback fonts can reshape Uthmani marks differently.',
      );
    });

    test('preload is a safe no-op for the bundled Quran font', () async {
      await expectLater(QuranText.preload(), completion(isEmpty));
    });
  });

  // ── Letter spacing — the primary diacritic-collision fix ─────────────────

  group('QuranText — letter spacing must be zero', () {
    // Arabic GPOS mark-positioning breaks when any non-zero letterSpacing is
    // applied.  Combining marks (harakat, maddah U+0653, superscript alif
    // U+0670, shadda) detach from their base glyphs and visually collide.
    // Explicit 0.0 blocks inheritance from the ambient Poppins Material theme
    // which carries ~0.25 sp on bodyMedium and ~0.5 sp on bodyLarge.

    testWidgets('ayah style has letterSpacing == 0.0, not null', (
      tester,
    ) async {
      final t = await _pumpText(tester, 'test', QuranText.style());
      expect(
        t.style?.letterSpacing,
        equals(0.0),
        reason:
            'null letterSpacing inherits Poppins theme values and breaks GPOS mark positioning',
      );
    });

    testWidgets('preview style has letterSpacing == 0.0', (tester) async {
      final t = await _pumpText(
        tester,
        'test',
        QuranText.style(size: QuranTextSize.preview),
      );
      expect(t.style?.letterSpacing, equals(0.0));
    });

    testWidgets('surahTitle has letterSpacing == 0.0', (tester) async {
      final t = await _pumpText(tester, 'سورة', HifzuTypography.surahTitle());
      expect(t.style?.letterSpacing, equals(0.0));
    });

    testWidgets('ayahInline has letterSpacing == 0.0', (tester) async {
      final t = await _pumpText(tester, 'بسم', HifzuTypography.ayahInline());
      expect(t.style?.letterSpacing, equals(0.0));
    });

    testWidgets('all Quran styles have wordSpacing == 0.0', (tester) async {
      final styles = [
        QuranText.style(),
        QuranText.style(size: QuranTextSize.preview),
        HifzuTypography.surahTitle(),
        HifzuTypography.ayahInline(),
      ];

      for (final style in styles) {
        final t = await _pumpText(tester, 'test', style);
        expect(t.style?.wordSpacing, equals(0.0));
      }
    });
  });

  // ── Line height — must clear stacked Uthmani combining marks ─────────────

  group('QuranText — line height for diacritics', () {
    // Uthmani text stacks up to three marks above a single glyph (e.g.,
    // fatha + superscript alif + maddah in يَـٰٓ from Al-Kafirun 1).
    // Line height must be at least 1.8× the font size to prevent inter-line
    // mark collision and glyph clipping in scrolling ayah lists.

    testWidgets('ayah style has height >= 1.8', (tester) async {
      final t = await _pumpText(tester, 'test', QuranText.style());
      expect(t.style?.fontSize, equals(34));
      expect(
        t.style?.height,
        equals(2.05),
        reason:
            'Global QuranText should keep the spacious mushaf-style line height',
      );
    });

    testWidgets('preview style has height >= 1.8', (tester) async {
      final t = await _pumpText(
        tester,
        'test',
        QuranText.style(size: QuranTextSize.preview),
      );
      expect(t.style?.fontSize, equals(27));
      expect(t.style?.height, equals(2.0));
    });

    testWidgets(
      'surahTitle height >= 1.8 (was 1.4 — clipped madd marks in AppBar)',
      (tester) async {
        final t = await _pumpText(tester, 'سورة', HifzuTypography.surahTitle());
        expect(t.style?.height, greaterThanOrEqualTo(1.8));
      },
    );

    testWidgets(
      'ayahInline height >= 1.8 (was 1.5 — too tight for stacked marks)',
      (tester) async {
        final t = await _pumpText(tester, 'بسم', HifzuTypography.ayahInline());
        expect(t.style?.height, greaterThanOrEqualTo(1.8));
      },
    );

    testWidgets('QuranText applies strut and height behavior', (tester) async {
      await tester.pumpWidget(_wrap(const QuranText(_alKafirun1Cto)));
      await tester.pump();

      final textWidget = tester.widget<Text>(find.byType(Text));
      expect(textWidget.strutStyle?.fontFamily, equals('ScheherazadeNew'));
      expect(textWidget.strutStyle?.fontFamilyFallback, isNull);
      expect(textWidget.strutStyle?.height, greaterThanOrEqualTo(1.9));
      expect(textWidget.strutStyle?.forceStrutHeight, isTrue);
      expect(textWidget.textHeightBehavior?.applyHeightToFirstAscent, isTrue);
      expect(textWidget.textHeightBehavior?.applyHeightToLastDescent, isTrue);
    });
  });

  // ── Widget smoke tests — combined marks render without error ─────────────

  group('QuranText — Uthmani text renders without crash', () {
    testWidgets('Al-Kafirun 1 (three stacked marks on يَـٰٓ)', (tester) async {
      await tester.pumpWidget(_wrap(const QuranText(_alKafirun1)));
      await tester.pump();
      expect(find.byType(Text), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Ar-Rahman verse (maddah on alif: الرَّحْمَـٰنِ)', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const QuranText(_rahmaan)));
      await tester.pump();
      expect(find.byType(Text), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Maalik Yawm (shadda + alif-lam shamsiyya)', (tester) async {
      await tester.pumpWidget(_wrap(const QuranText(_malikYawm)));
      await tester.pump();
      expect(find.byType(Text), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all CTO stress strings render without mutation or crash', (
      tester,
    ) async {
      const samples = [
        _alKafirun1Cto,
        _ulaika,
        _rahmaan,
        _malikYawm,
        _falaqDense,
        _kawtharDense,
      ];

      for (final sample in samples) {
        await tester.pumpWidget(_wrap(QuranText(sample)));
        await tester.pump();

        final textWidget = tester.widget<Text>(find.byType(Text));
        expect(textWidget.data, equals(sample));
        expect(textWidget.textDirection, equals(TextDirection.rtl));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('preview size renders Al-Kafirun 1 without crash', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const QuranText(_alKafirun1, size: QuranTextSize.preview)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  // ── Style isolation — Poppins theme must not bleed into Quran text ────────

  group('QuranText — style isolation from Material theme', () {
    testWidgets('explicit letterSpacing 0.0 blocks Poppins theme bleed-through', (
      tester,
    ) async {
      // Simulate the real app ambient: Poppins text theme with non-zero
      // letter spacing on bodyMedium (as Material 3 specifies ~0.25 sp).
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            textTheme: const TextTheme(
              bodyMedium: TextStyle(letterSpacing: 0.5),
              bodyLarge: TextStyle(letterSpacing: 1.0),
            ),
          ),
          home: const Scaffold(body: QuranText(_alKafirun1)),
        ),
      );
      await tester.pump();

      final textWidget = tester.widget<Text>(find.byType(Text));
      expect(
        textWidget.style?.letterSpacing,
        equals(0.0),
        reason:
            'QuranText carries explicit 0.0 letterSpacing; must not inherit 0.5 from Poppins theme',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'QuranText enforces RTL direction regardless of ambient Directionality',
      (tester) async {
        await tester.pumpWidget(
          const Directionality(
            textDirection: TextDirection.ltr,
            child: MaterialApp(home: Scaffold(body: QuranText(_alKafirun1))),
          ),
        );
        await tester.pump();

        final textWidget = tester.widget<Text>(find.byType(Text));
        expect(textWidget.textDirection, equals(TextDirection.rtl));
      },
    );
  });

  group('Quran typography QA fixture', () {
    testWidgets('renders every stress string through QuranText', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: QuranTypographyTestFixture())),
      );
      await tester.pump();

      for (final sample in QuranTypographyTestFixture.stressStrings) {
        expect(
          find.byWidgetPredicate((w) => w is QuranText && w.text == sample),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('QuranText — critical surface source audit', () {
    String read(String path) => File(path).readAsStringSync();

    test('Hafazan page displays ayah text via QuranText', () {
      final source = read(
        'lib/features/hafazan/presentation/pages/hafazan_page.dart',
      );
      expect(
        source,
        contains(
          'QuranText(\n                                            attempt.ayah.text',
        ),
      );
    });

    test('Murajaah session displays ayah text via QuranText', () {
      final source = read(
        'lib/features/murajaah/presentation/pages/murajaah_session_page.dart',
      );
      expect(
        source,
        contains(
          'QuranText(\n                                          entry.ayahText',
        ),
      );
    });

    test('Surah detail displays ayah text via QuranText', () {
      final source = read(
        'lib/features/hafazan/presentation/pages/surah_detail_page.dart',
      );
      expect(source, contains('QuranText(ayah.text'));
    });

    test('Mutalaah reader displays ayah text via QuranText', () {
      final source = read(
        'lib/features/mutalaah/presentation/pages/mutalaah_read_page.dart',
      );
      expect(source, contains('QuranText(ayah.text'));
    });

    test('Murajaah surah detail displays ayah text via QuranText', () {
      final source = read(
        'lib/features/murajaah/presentation/pages/surah_hafalan_detail_page.dart',
      );
      expect(source, contains('QuranText(entry.ayahText'));
    });

    test('Live Recitation word display renders Quran words via QuranText', () {
      final source = read(
        'lib/features/live_recitation/presentation/widgets/live_word_display.dart',
      );
      expect(source, contains('QuranText(parts.single.text'));
      expect(source, contains('QuranText(part.text'));
    });

    test('Semak Bacaan sheet and result display Quran target via QuranText', () {
      final sheet = read(
        'lib/features/ai_recitation/presentation/widgets/semak_bacaan_sheet.dart',
      );
      final result = read(
        'lib/features/ai_recitation/presentation/widgets/semak_bacaan_result.dart',
      );
      expect(
        sheet,
        contains('QuranText(\n                      widget.targetText'),
      );
      expect(result, contains('QuranText(ayah.targetText'));
      expect(result, contains('QuranText(error.target'));
    });
  });
}
