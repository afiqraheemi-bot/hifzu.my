import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/mutalaah/presentation/pages/mutalaah_page.dart';
import 'package:hifzu_mobile/features/mutalaah/presentation/pages/mutalaah_read_page.dart';

void main() {
  testWidgets('Mutalaah shows Juz navigation and filters surahs', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahsProvider.overrideWith(
            (ref) async => const [_fatihah, _naba, _nas],
          ),
        ],
        child: const MaterialApp(home: MutalaahPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mutalaah'), findsWidgets);
    expect(find.text('Navigasi Juz'), findsOneWidget);
    expect(find.text('Pilih Surah'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('An-Naba'), findsOneWidget);

    final juzScroller = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.right,
    );
    await tester.scrollUntilVisible(
      find.text('Juz 30'),
      400,
      scrollable: juzScroller,
    );
    await tester.tap(find.text('Juz 30'));
    await tester.pumpAndSettle();

    expect(find.text('Juz 30'), findsWidgets);
    expect(find.text('Al-Fatihah'), findsNothing);
    expect(find.text('An-Naba'), findsOneWidget);
    expect(find.text('An-Nas'), findsOneWidget);
  });

  testWidgets('Mutalaah reader renders QuranText only without translation', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahAyahsProvider.overrideWith(
            (ref, surah) async => const [
              Ayah(
                id: 'ayah-1',
                number: 1,
                text: 'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
                translation: 'Say, He is Allah, One',
              ),
            ],
          ),
        ],
        child: const MaterialApp(
          home: MutalaahReadPage(surahId: 'surah-112', surah: _ikhlas),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(QuranText), findsWidgets);
    expect(find.text('Say, He is Allah, One'), findsNothing);
    expect(find.text('Pilih Sasaran Hafazan'), findsOneWidget);
  });
}

const _fatihah = Surah(
  id: 'surah-1',
  number: 1,
  nameArabic: 'الفاتحة',
  name: 'Al-Fatihah',
  ayahCount: 7,
);

const _naba = Surah(
  id: 'surah-78',
  number: 78,
  nameArabic: 'النبأ',
  name: 'An-Naba',
  ayahCount: 40,
);

const _nas = Surah(
  id: 'surah-114',
  number: 114,
  nameArabic: 'الناس',
  name: 'An-Nas',
  ayahCount: 6,
);

const _ikhlas = Surah(
  id: 'surah-112',
  number: 112,
  nameArabic: 'الإخلاص',
  name: 'Al-Ikhlas',
  ayahCount: 4,
);
