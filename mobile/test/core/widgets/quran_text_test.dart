import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hifzu_mobile/core/theme/hifzu_typography.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';

// ── Test constants ─────────────────────────────────────────────────────────

// Samples chosen for combined-mark density: each contains superscript alif
// (U+0670), maddah (U+0653), or multiple stacked harakāt that exercise the
// GPOS mark-positioning paths in Amiri Quran.
const _alKafirun1 = 'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ';
const _rahmaan = 'الرَّحْمَـٰنِ الرَّحِيمِ';
const _malikYawm = 'مَالِكِ يَوْمِ الدِّينِ';

// ── Helpers ────────────────────────────────────────────────────────────────

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

// Pumps a Text widget with [style] and returns the rendered widget.
// Drains the Google Fonts async font-load side effect via tester.pump().
Future<Text> _pumpText(
  WidgetTester tester,
  String text,
  TextStyle style,
) async {
  await tester.pumpWidget(_wrap(Text(text, style: style)));
  // One pump is enough to flush the microtask that Google Fonts schedules
  // when calling amiriQuran().  In testWidgets the Flutter zone handles the
  // allowRuntimeFetching failure gracefully (it does not reach the exception
  // queue, hence existing smoke tests pass with tester.takeException()==null).
  await tester.pump();
  return tester.widget<Text>(
    find.byWidgetPredicate((w) => w is Text && w.data == text),
  );
}

// ── Tests ──────────────────────────────────────────────────────────────────

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    // Block HTTP fetches so Google Fonts does not attempt network calls.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  // ── Font family & fallback ───────────────────────────────────────────────

  group('QuranText — font family', () {
    testWidgets('uses Amiri Quran as primary font family', (tester) async {
      final t = await _pumpText(tester, 'test', QuranText.style());
      // Google Fonts appends the variant: 'AmiriQuran_regular'.
      // We verify it starts with 'AmiriQuran', not 'Poppins' or system fonts.
      expect(
        t.style?.fontFamily,
        startsWith('AmiriQuran'),
        reason:
            'Primary font must be Amiri Quran, not a Poppins or system fallback',
      );
    });

    testWidgets('preview size also uses Amiri Quran font family', (tester) async {
      final t = await _pumpText(
        tester,
        'test',
        QuranText.style(size: QuranTextSize.preview),
      );
      expect(t.style?.fontFamily, startsWith('AmiriQuran'));
    });

    testWidgets('surahTitle uses Amiri Quran font family', (tester) async {
      final t = await _pumpText(tester, 'سورة', HifzuTypography.surahTitle());
      expect(t.style?.fontFamily, startsWith('AmiriQuran'));
    });

    testWidgets('ayahInline uses Amiri Quran font family', (tester) async {
      final t = await _pumpText(tester, 'بسم', HifzuTypography.ayahInline());
      expect(t.style?.fontFamily, startsWith('AmiriQuran'));
    });

    testWidgets('has Arabic font family fallback chain', (tester) async {
      final t = await _pumpText(tester, 'test', QuranText.style());
      expect(t.style?.fontFamilyFallback, HifzuTypography.quranFontFallback);
      expect(t.style?.fontFamilyFallback, contains('Amiri'));
      expect(t.style?.fontFamilyFallback, contains('Scheherazade New'));
      expect(t.style?.fontFamilyFallback, contains('Noto Naskh Arabic'));
    });
  });

  // ── Letter spacing — the primary diacritic-collision fix ─────────────────

  group('QuranText — letter spacing must be zero', () {
    // Arabic GPOS mark-positioning breaks when any non-zero letterSpacing is
    // applied.  Combining marks (harakat, maddah U+0653, superscript alif
    // U+0670, shadda) detach from their base glyphs and visually collide.
    // Explicit 0.0 blocks inheritance from the ambient Poppins Material theme
    // which carries ~0.25 sp on bodyMedium and ~0.5 sp on bodyLarge.

    testWidgets('ayah style has letterSpacing == 0.0, not null', (tester) async {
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
  });

  // ── Line height — must clear stacked Uthmani combining marks ─────────────

  group('QuranText — line height for diacritics', () {
    // Uthmani text stacks up to three marks above a single glyph (e.g.,
    // fatha + superscript alif + maddah in يَـٰٓ from Al-Kafirun 1).
    // Line height must be at least 1.8× the font size to prevent inter-line
    // mark collision and glyph clipping in scrolling ayah lists.

    testWidgets('ayah style has height >= 1.8', (tester) async {
      final t = await _pumpText(tester, 'test', QuranText.style());
      expect(
        t.style?.height,
        greaterThanOrEqualTo(1.8),
        reason: 'Stacked Uthmani marks need ≥ 1.8× line height',
      );
    });

    testWidgets('preview style has height >= 1.8', (tester) async {
      final t = await _pumpText(
        tester,
        'test',
        QuranText.style(size: QuranTextSize.preview),
      );
      expect(t.style?.height, greaterThanOrEqualTo(1.8));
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
  });

  // ── Widget smoke tests — combined marks render without error ─────────────

  group('QuranText — Uthmani text renders without crash', () {
    testWidgets('Al-Kafirun 1 (three stacked marks on يَـٰٓ)', (tester) async {
      await tester.pumpWidget(_wrap(const QuranText(_alKafirun1)));
      await tester.pump();
      expect(find.byType(Text), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Ar-Rahman verse (maddah on alif: الرَّحْمَـٰنِ)', (tester) async {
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

    testWidgets('preview size renders Al-Kafirun 1 without crash', (tester) async {
      await tester.pumpWidget(
        _wrap(const QuranText(_alKafirun1, size: QuranTextSize.preview)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  // ── Style isolation — Poppins theme must not bleed into Quran text ────────

  group('QuranText — style isolation from Material theme', () {
    testWidgets(
      'explicit letterSpacing 0.0 blocks Poppins theme bleed-through',
      (tester) async {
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
            home: const Scaffold(
              body: QuranText(_alKafirun1),
            ),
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
      },
    );

    testWidgets(
      'QuranText enforces RTL direction regardless of ambient Directionality',
      (tester) async {
        await tester.pumpWidget(
          const Directionality(
            textDirection: TextDirection.ltr,
            child: MaterialApp(
              home: Scaffold(body: QuranText(_alKafirun1)),
            ),
          ),
        );
        await tester.pump();

        final textWidget = tester.widget<Text>(find.byType(Text));
        expect(textWidget.textDirection, equals(TextDirection.rtl));
      },
    );
  });
}
