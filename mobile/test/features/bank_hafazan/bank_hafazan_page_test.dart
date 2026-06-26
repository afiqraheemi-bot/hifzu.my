import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/bank_hafazan/presentation/pages/bank_hafazan_page.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';

void main() {
  testWidgets('groups and sorts bank entries by surah', (tester) async {
    final entries = [
      _entry('3', 114, 'An-Nas', 3),
      _entry('1', 1, 'Al-Fatihah', 2),
      _entry('2', 114, 'An-Nas', 1),
      _entry('4', 1, 'Al-Fatihah', 1),
    ];
    final container = ProviderContainer(
      overrides: [
        bankEntriesProvider('child-1').overrideWith((ref) async => entries),
      ],
    );
    addTearDown(container.dispose);
    container.read(selectedChildProvider.notifier).select('child-1');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: BankHafazanContent()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('surah-card-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('surah-card-114')), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('An-Nas'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Al-Fatihah')).dy,
      lessThan(tester.getTopLeft(find.text('An-Nas')).dy),
    );
    expect(find.text('2/7 ayat · Ayah 1-2'), findsOneWidget);
    expect(find.text('2/6 ayat · Ayah 1-3'), findsOneWidget);

    expect(find.text('Al-Fatihah ayah 1'), findsNothing);
    expect(find.text('Al-Fatihah ayah 2'), findsNothing);
    expect(find.text('An-Nas ayah 1'), findsNothing);
    expect(find.text('An-Nas ayah 3'), findsNothing);
    expect(find.text('Buka surah'), findsNWidgets(2));
  });
}

BankEntry _entry(String id, int surahNumber, String surahName, int ayah) =>
    BankEntry(
      id: id,
      status: 'memorized',
      ayahId: 'ayah-$id',
      surahId: 'surah-$surahNumber',
      surahNumber: surahNumber,
      surahAyahCount: surahNumber == 1 ? 7 : 6,
      ayahNumber: ayah,
      ayahText: '$surahName ayah $ayah',
      surahName: surahName,
      surahNameArabic: surahName,
      nextRevisionAt: DateTime(2099, 1, 1),
      retentionScore: 80,
    );
