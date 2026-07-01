import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/quran_browser_page.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/surah_detail_page.dart';

// Uthmani form of the Basmala: Alef Wasla (ٱ / U+0671) on both 'al-' prefixes
// and tatweel+superscript-alif (ـٰ / U+0640 U+0670) on al-Rahmaan.
// This must match the hardcoded string in _BasmalaCard in surah_detail_page.dart.
const _uthmaniBasmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';

void main() {
  const surah = Surah(
    id: 'surah-1',
    number: 1,
    nameArabic: 'الفاتحة',
    name: 'Al-Fatihah',
    ayahCount: 7,
  );

  testWidgets('shows the available surahs', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahsProvider.overrideWith((ref) async => const [surah]),
        ],
        child: const MaterialApp(home: QuranBrowserPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Al-Quran'), findsOneWidget);
    expect(find.text('Senarai Surah'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('7 ayat'), findsOneWidget);
    expect(find.byType(QuranText), findsOneWidget);
    expect(find.text('7 ayahs'), findsNothing);
  });

  testWidgets('shows every ayah in the selected surah', (tester) async {
    const ayahs = [
      Ayah(
        id: 'ayah-1',
        number: 1,
        text: 'بسم الله الرحمن الرحيم',
        translation: 'In the name of Allah',
      ),
      Ayah(
        id: 'ayah-2',
        number: 2,
        text: 'الحمد لله رب العالمين',
        translation: 'All praise is for Allah',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith((ref, requestedSurah) async {
            expect(requestedSurah.id, surah.id);
            return ayahs;
          }),
        ],
        child: const MaterialApp(
          home: SurahDetailPage(surahId: 'surah-1', surah: surah),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byType(QuranText),
      findsNWidgets(5),
    ); // app bar + header + basmala + 2 ayahs
    expect(find.text('Al-Fatihah'), findsNothing);
    expect(find.text('In the name of Allah'), findsNothing);
    expect(find.text('All praise is for Allah'), findsNothing);
  });

  group('Basmala — display and exclusion', () {
    const ayahs = [
      Ayah(id: 'ayah-1', number: 1, text: 'بسم الله الرحمن الرحيم'),
    ];

    testWidgets('Basmala is shown for a non-At-Tawbah surah', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            surahAyahsProvider.overrideWith(
              (ref, _) async => ayahs,
            ),
          ],
          child: const MaterialApp(
            home: SurahDetailPage(surahId: 'surah-1', surah: surah),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (w) => w is QuranText && w.text == _uthmaniBasmala,
        ),
        findsOneWidget,
        reason:
            'Basmala must be present and rendered through QuranText for surah 1',
      );
    });

    testWidgets('Basmala is rendered via QuranText widget', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            surahAyahsProvider.overrideWith(
              (ref, _) async => ayahs,
            ),
          ],
          child: const MaterialApp(
            home: SurahDetailPage(surahId: 'surah-1', surah: surah),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Must use QuranText (Amiri Quran, letterSpacing 0.0, RTL) — not a plain
      // Text widget — so Poppins theme letter spacing cannot bleed through.
      expect(
        find.byWidgetPredicate(
          (w) => w is QuranText && w.text == _uthmaniBasmala,
        ),
        findsOneWidget,
        reason: 'Basmala must be a QuranText, not a plain Text widget',
      );
      final textWidget = tester.widget<Text>(
        find.byWidgetPredicate(
          (w) => w is Text && w.data == _uthmaniBasmala,
        ),
      );
      expect(textWidget.textDirection, TextDirection.rtl);
    });

    testWidgets('Basmala is NOT shown before Surah At-Tawbah', (tester) async {
      const tawbah = Surah(
        id: 'surah-9',
        number: 9,
        nameArabic: 'التوبة',
        name: 'At-Tawbah',
        ayahCount: 129,
      );
      const tawbahAyahs = [
        Ayah(
          id: 'ayah-1',
          number: 1,
          text: 'بَرَاءَةٌ مِّنَ اللَّهِ وَرَسُولِهِ',
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            surahAyahsProvider.overrideWith(
              (ref, _) async => tawbahAyahs,
            ),
          ],
          child: const MaterialApp(
            home: SurahDetailPage(surahId: 'surah-9', surah: tawbah),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (w) => w is QuranText && w.text == _uthmaniBasmala,
        ),
        findsNothing,
        reason: 'Basmala must be suppressed before Surah At-Tawbah (9)',
      );
      // Surah 9 first ayah must still render.
      expect(
        find.text('بَرَاءَةٌ مِّنَ اللَّهِ وَرَسُولِهِ'),
        findsOneWidget,
      );
    });
  });
}
