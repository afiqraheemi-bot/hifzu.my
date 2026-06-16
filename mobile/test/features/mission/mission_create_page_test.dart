import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission_surah_option.dart';
import 'package:hifzu_mobile/features/mission/presentation/pages/mission_create_page.dart';

void main() {
  testWidgets('surah picker shows mission and memorization statuses', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        missionSurahOptionsProvider(
          'child-1',
        ).overrideWith((ref) async => _options),
      ],
    );
    addTearDown(container.dispose);
    container.read(selectedChildProvider.notifier).select('child-1');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MissionCreatePage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mission-surah-picker')));
    await tester.pumpAndSettle();

    expect(find.text('Dalam Misi'), findsOneWidget);
    expect(find.text('Sudah Hafal'), findsOneWidget);
    expect(find.text('Sebahagian Hafal'), findsOneWidget);
    expect(find.text('111. Al-Masad (5 ayah)'), findsOneWidget);
  });

  testWidgets(
    'fully occupied surahs are disabled and partial surahs use a free range',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          missionSurahOptionsProvider(
            'child-1',
          ).overrideWith((ref) async => _options),
        ],
      );
      addTearDown(container.dispose);
      container.read(selectedChildProvider.notifier).select('child-1');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: MissionCreatePage()),
        ),
      );
      await tester.pumpAndSettle();

      final picker = tester.widget<DropdownButton<MissionSurahOption>>(
        find.byType(DropdownButton<MissionSurahOption>),
      );
      final activeItem = picker.items!.singleWhere(
        (item) => item.value!.surah.id == 'active',
      );
      final fullItem = picker.items!.singleWhere(
        (item) => item.value!.surah.id == 'full',
      );
      expect(activeItem.enabled, isFalse);
      expect(fullItem.enabled, isFalse);

      await tester.tap(find.byKey(const ValueKey('mission-surah-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('113. An-Naas (6 ayah)'));
      await tester.pumpAndSettle();

      final fields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      );
      expect(fields.elementAt(0).controller!.text, '3');
      expect(fields.elementAt(1).controller!.text, '6');
    },
  );
}

const _options = [
  MissionSurahOption(
    surah: Surah(
      id: 'available',
      number: 111,
      nameArabic: 'Al-Masad',
      name: 'Al-Masad',
      ayahCount: 5,
    ),
    status: MissionSurahStatus.available,
  ),
  MissionSurahOption(
    surah: Surah(
      id: 'full',
      number: 112,
      nameArabic: 'Al-Ikhlas',
      name: 'Al-Ikhlas',
      ayahCount: 4,
    ),
    status: MissionSurahStatus.fullyMemorized,
    memorizedAyahNumbers: {1, 2, 3, 4},
  ),
  MissionSurahOption(
    surah: Surah(
      id: 'partial',
      number: 113,
      nameArabic: 'An-Naas',
      name: 'An-Naas',
      ayahCount: 6,
    ),
    status: MissionSurahStatus.partiallyMemorized,
    memorizedAyahNumbers: {1, 2},
  ),
  MissionSurahOption(
    surah: Surah(
      id: 'active',
      number: 114,
      nameArabic: 'Al-Falaq',
      name: 'Al-Falaq',
      ayahCount: 5,
    ),
    status: MissionSurahStatus.activeMission,
    activeMissionRanges: [MissionAyahRange(start: 1, end: 5)],
  ),
];
