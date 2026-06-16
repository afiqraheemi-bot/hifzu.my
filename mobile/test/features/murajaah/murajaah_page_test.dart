import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/surah_hafalan_group.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/murajaah/presentation/pages/murajaah_page.dart';
import 'package:hifzu_mobile/features/murajaah/presentation/pages/surah_hafalan_detail_page.dart';
import 'package:just_audio/just_audio.dart';

// Minimal fake — prevents real just_audio platform channel calls in tests.
class _FakeAudioPlayer implements AudioPlayer {
  @override
  Future<void> stop() async {}
  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    dynamic tag,
    Duration? initialPosition,
    bool preload = true,
  }) async => null;
  @override
  Future<void> play() async {}
  @override
  Future<void> dispose() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} not implemented',
  );
}

void main() {
  testWidgets('Murajaah shows one compact card per surah without tabs', (
    tester,
  ) async {
    final container = _container();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MurajaahPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TabBar), findsNothing);
    expect(find.byType(TabBarView), findsNothing);
    expect(find.byKey(const ValueKey('surah-card-112')), findsOneWidget);
    expect(find.text('Al-Ikhlas'), findsOneWidget);
    expect(find.text('2/4 ayat · Ayah 1-2'), findsOneWidget);
    expect(find.text('Buka surah'), findsOneWidget);
    expect(find.text('Ayah Arabic 1'), findsNothing);
    expect(find.text('Ayah Arabic 2'), findsNothing);
  });

  testWidgets('tapping a surah opens ordered detail and placeholder notice', (
    tester,
  ) async {
    final container = _container();
    addTearDown(container.dispose);
    final router = GoRouter(
      initialLocation: AppRoutes.murajaah,
      routes: [
        GoRoute(
          path: AppRoutes.murajaah,
          builder: (context, state) => const MurajaahPage(),
        ),
        GoRoute(
          path: AppRoutes.murajaahSurah,
          builder: (context, state) => SurahHafalanDetailPage(
            surahId: state.pathParameters['surahId']!,
            initialGroup: state.extra! as SurahHafalanGroup,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('surah-card-112')));
    await tester.pumpAndSettle();

    expect(find.text('Ayah Arabic 1'), findsOneWidget);
    expect(find.text('Ayah Arabic 2'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Ayah Arabic 1')).dy,
      lessThan(tester.getTopLeft(find.text('Ayah Arabic 2')).dy),
    );
    expect(find.text('Purata retensi'), findsOneWidget);
    expect(find.text('Murajaah seterusnya'), findsOneWidget);

    await tester.tap(find.text('Semak Bacaan'));
    await tester.pump();
    expect(
      find.text('Fungsi semak bacaan akan diaktifkan dalam fasa seterusnya.'),
      findsOneWidget,
    );
  });
}

ProviderContainer _container() {
  final container = ProviderContainer(
    overrides: [
      bankEntriesProvider('child-1').overrideWith(
        (ref) async => [_entry(id: '2', ayah: 2), _entry(id: '1', ayah: 1)],
      ),
    ],
  );
  container.read(selectedChildProvider.notifier).select('child-1');
  return container;
}

BankEntry _entry({required String id, required int ayah}) => BankEntry(
  id: id,
  status: 'memorized',
  ayahId: 'ayah-$id',
  surahId: 'surah-112',
  surahNumber: 112,
  surahAyahCount: 4,
  ayahNumber: ayah,
  ayahText: 'Ayah Arabic $ayah',
  surahName: 'Al-Ikhlas',
  surahNameArabic: 'الإخلاص',
  nextRevisionAt: DateTime.now().add(const Duration(days: 6)),
  retentionScore: ayah == 1 ? 80 : 90,
);
