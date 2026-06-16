import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/quran_browser_page.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/surah_detail_page.dart';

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
    expect(find.text('الفاتحة'), findsOneWidget);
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

    expect(find.text('الفاتحة'), findsWidgets);
    expect(find.text('Al-Fatihah'), findsNothing);
    expect(find.text('بسم الله الرحمن الرحيم'), findsOneWidget);
    expect(find.text('الحمد لله رب العالمين'), findsOneWidget);
    expect(find.text('In the name of Allah'), findsNothing);
    expect(find.text('All praise is for Allah'), findsNothing);
  });
}
