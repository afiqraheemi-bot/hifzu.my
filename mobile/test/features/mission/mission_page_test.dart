import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:hifzu_mobile/features/mission/presentation/pages/mission_page.dart';

void main() {
  testWidgets('shows every active user mission', (tester) async {
    final missions = [
      _mission('mission-1', 'An-Nas', 'surah-114', 1, 3),
      _mission('mission-2', 'Al-Falaq', 'surah-113', 2, 5),
      Mission(
        id: 'mission-3',
        title: 'Completed',
        status: 'completed',
        surahs: const [],
      ),
    ];
    final container = ProviderContainer(
      overrides: [
        missionsProvider('child-1').overrideWith((ref) async => missions),
        bankEntriesProvider('child-1').overrideWith((ref) async => const []),
      ],
    );
    addTearDown(container.dispose);
    container.read(selectedChildProvider.notifier).select('child-1');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MissionPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 sasaran hafazan sedang berjalan'), findsOneWidget);
    expect(find.text('An-Nas'), findsOneWidget);
    expect(find.text('Ayah 1-3'), findsOneWidget);
    expect(find.text('Al-Falaq'), findsOneWidget);
    expect(find.text('Ayah 2-5'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    expect(find.text('Mulakan hafazan'), findsNWidgets(2));
  });
}

Mission _mission(
  String id,
  String surahName,
  String surahId,
  int start,
  int end,
) => Mission(
  id: id,
  title: 'Misi $surahName',
  status: 'active',
  surahs: [
    MissionSurah(
      surahId: surahId,
      startAyah: start,
      endAyah: end,
      name: surahName,
    ),
  ],
);
