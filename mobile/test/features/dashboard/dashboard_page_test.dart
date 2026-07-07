import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/pwa/pwa_install_provider.dart';
import 'package:hifzu_mobile/core/pwa/pwa_install_service.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_logo.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/child/domain/entities/child.dart';
import 'package:hifzu_mobile/features/dashboard/application/dashboard_providers.dart';
import 'package:hifzu_mobile/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:hifzu_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  for (final width in [360.0, 390.0, 430.0, 768.0]) {
    testWidgets('dashboard stays minimal without overflow at ${width}px', (
      tester,
    ) async {
      await binding.setSurfaceSize(Size(width, 820));
      addTearDown(() => binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [
          childrenProvider.overrideWith((ref) async => const [_longNameChild]),
          dashboardProvider('child-1').overrideWith(
            (ref) async => const DashboardSummary(
              totalXp: 25,
              currentStreak: 3,
              masteredAyahs: 2,
              memorizedAyahs: 4,
              dueMurajaah: 2,
            ),
          ),
          activeMissionProvider(
            'child-1',
          ).overrideWith((ref) async => _mission),
          bankEntriesProvider(
            'child-1',
          ).overrideWith((ref) async => _bankEntries),
        ],
      );
      addTearDown(container.dispose);
      container.read(selectedChildProvider.notifier).select('child-1');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: DashboardPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HifzuLogo), findsOneWidget);
      expect(find.byTooltip('Profil'), findsOneWidget);
      expect(find.byType(HifzuStudentAvatar), findsOneWidget);
      expect(find.text(_longNameChild.name), findsNothing);
      expect(find.text(_profileChipLabel(_longNameChild.name)), findsOneWidget);
      final chipSize = tester.getSize(find.byTooltip('Profil'));
      expect(chipSize.height, 44);
      expect(find.text('Assalamualaikum,'), findsOneWidget);
      expect(find.text('Aisyah.'), findsOneWidget);
      expect(find.text('Bersedia sambung hafazan hari ini?'), findsOneWidget);
      expect(find.text('Sambung sesi terakhir'), findsOneWidget);
      expect(find.text('Sambung Hafazan'), findsOneWidget);
      expect(find.text('Mod pembelajaran'), findsOneWidget);
      expect(find.text('Mutalaah'), findsOneWidget);
      expect(find.text('Baca sambil melihat Mushaf'), findsOneWidget);
      expect(find.text('Hafazan'), findsOneWidget);
      expect(find.text('Hafal sabak baharu'), findsOneWidget);
      expect(find.text('Murajaah'), findsOneWidget);
      expect(find.text('Ulang hafalan terdahulu'), findsOneWidget);
      expect(find.text('Ringkasan'), findsOneWidget);
      expect(find.text('Sasaran hari ini'), findsOneWidget);
      expect(find.text('An-Nas · Ayah 1-4'), findsOneWidget);
      expect(find.text('Streak semasa'), findsOneWidget);
      expect(find.text('3 hari'), findsOneWidget);
      expect(find.text('Kemajuan terkini'), findsOneWidget);
      expect(find.text('4 ayat · 1 surah'), findsOneWidget);

      expect(find.text('Teruskan perjalanan tahfiz'), findsNothing);
      expect(find.text('Seterusnya'), findsNothing);
      expect(find.text('Teruskan hari ini'), findsNothing);
      expect(find.text('Semak Bacaan'), findsNothing);
      expect(find.text('Misi aktif'), findsNothing);
      expect(find.text('Murajaah hari ini'), findsNothing);
      expect(find.text('Hari berturut-turut'), findsNothing);
      expect(find.text('Al-Quran'), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('dashboard shows three engines and compact release summary', (
    tester,
  ) async {
    await binding.setSurfaceSize(const Size(360, 820));
    addTearDown(() => binding.setSurfaceSize(null));

    final container = ProviderContainer(
      overrides: [
        childrenProvider.overrideWith((ref) async => const [_longNameChild]),
        dashboardProvider('child-1').overrideWith(
          (ref) async => const DashboardSummary(
            totalXp: 25,
            currentStreak: 3,
            masteredAyahs: 2,
            memorizedAyahs: 4,
            dueMurajaah: 0,
          ),
        ),
        activeMissionProvider('child-1').overrideWith((ref) async => _mission),
        bankEntriesProvider(
          'child-1',
        ).overrideWith((ref) async => _multiSurahBankEntries),
      ],
    );
    addTearDown(container.dispose);
    container.read(selectedChildProvider.notifier).select('child-1');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DashboardPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mutalaah'), findsOneWidget);
    expect(find.text('Hafazan'), findsOneWidget);
    expect(find.text('Murajaah'), findsOneWidget);
    expect(find.text('Sambung sesi terakhir'), findsOneWidget);
    expect(find.text('Sambung Hafazan'), findsOneWidget);
    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('4 ayat · 2 surah'), findsOneWidget);
    expect(find.text('Hari berturut-turut'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('engine cards highlight on press without default hero card', (
    tester,
  ) async {
    await binding.setSurfaceSize(const Size(390, 820));
    addTearDown(() => binding.setSurfaceSize(null));

    final pwaService = _FakePwaInstallService(const PwaInstallState.hidden());
    addTearDown(pwaService.dispose);

    await _pumpDashboard(tester, pwaService);

    const engineLabels = ['Mutalaah', 'Hafazan', 'Murajaah'];
    for (final label in engineLabels) {
      final decoration = _engineCardDecoration(tester, label);
      expect(
        decoration.gradient,
        isNull,
        reason: '$label should not start with selected purple styling.',
      );
      expect(decoration.color, HifzuPalette.surface);
    }

    for (final label in engineLabels) {
      final gesture = await tester.startGesture(
        tester.getCenter(find.text(label)),
      );
      await tester.pump(const Duration(milliseconds: 150));

      final highlighted = _engineCardDecoration(tester, label);
      expect(
        highlighted.color,
        HifzuPalette.softPurple,
        reason: '$label should use soft purple highlight while pressed.',
      );
      expect(highlighted.gradient, isNull);

      for (final other in engineLabels.where((engine) => engine != label)) {
        expect(
          _engineCardDecoration(tester, other).color,
          HifzuPalette.surface,
          reason: '$other should remain neutral while $label is pressed.',
        );
      }

      await gesture.cancel();
      await tester.pumpAndSettle();
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('summary remains scrollable without bottom navigation overlap', (
    tester,
  ) async {
    await binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => binding.setSurfaceSize(null));

    final container = ProviderContainer(
      overrides: [
        childrenProvider.overrideWith((ref) async => const [_longNameChild]),
        dashboardProvider('child-1').overrideWith(
          (ref) async => const DashboardSummary(
            totalXp: 25,
            currentStreak: 3,
            masteredAyahs: 2,
            memorizedAyahs: 4,
            dueMurajaah: 0,
          ),
        ),
        activeMissionProvider('child-1').overrideWith((ref) async => _mission),
        bankEntriesProvider(
          'child-1',
        ).overrideWith((ref) async => _bankEntries),
      ],
    );
    addTearDown(container.dispose);
    container.read(selectedChildProvider.notifier).select('child-1');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DashboardPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Kemajuan terkini'), findsOneWidget);
    expect(find.text('4 ayat · 1 surah'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('4 ayat · 1 surah')).dy,
      lessThanOrEqualTo(640),
      reason: 'Last summary row should remain visible without bottom nav.',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard shows no-murajaah and create-mission states', (
    tester,
  ) async {
    await binding.setSurfaceSize(const Size(390, 820));
    addTearDown(() => binding.setSurfaceSize(null));

    final container = ProviderContainer(
      overrides: [
        childrenProvider.overrideWith((ref) async => const [_longNameChild]),
        dashboardProvider('child-1').overrideWith(
          (ref) async => const DashboardSummary(
            totalXp: 0,
            currentStreak: 0,
            masteredAyahs: 0,
            memorizedAyahs: 0,
            dueMurajaah: 0,
          ),
        ),
        activeMissionProvider('child-1').overrideWith((ref) async => null),
        bankEntriesProvider('child-1').overrideWith((ref) async => const []),
      ],
    );
    addTearDown(container.dispose);
    container.read(selectedChildProvider.notifier).select('child-1');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: DashboardPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada sasaran aktif'), findsOneWidget);
    expect(find.text('Mulakan misi hafazan'), findsOneWidget);
    expect(find.text('Cipta Misi Hafazan'), findsOneWidget);
    expect(find.text('0 hari'), findsOneWidget);
    expect(find.text('0 ayat · 0 surah'), findsOneWidget);
    expect(find.text('Buat Misi Pertama'), findsNothing);
    expect(find.text('Tiada murajaah hari ini'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile chip is right aligned and opens profile route', (
    tester,
  ) async {
    await binding.setSurfaceSize(const Size(360, 820));
    addTearDown(() => binding.setSurfaceSize(null));

    final container = ProviderContainer(
      overrides: [
        childrenProvider.overrideWith(
          (ref) async => const [_longNameChild, _secondChild],
        ),
        dashboardProvider('child-1').overrideWith(
          (ref) async => const DashboardSummary(
            totalXp: 25,
            currentStreak: 3,
            masteredAyahs: 2,
            memorizedAyahs: 4,
            dueMurajaah: 0,
          ),
        ),
        dashboardProvider('child-2').overrideWith(
          (ref) async => const DashboardSummary(
            totalXp: 0,
            currentStreak: 0,
            masteredAyahs: 0,
            memorizedAyahs: 0,
            dueMurajaah: 0,
          ),
        ),
        activeMissionProvider('child-1').overrideWith((ref) async => _mission),
        activeMissionProvider('child-2').overrideWith((ref) async => null),
        bankEntriesProvider(
          'child-1',
        ).overrideWith((ref) async => _bankEntries),
        bankEntriesProvider('child-2').overrideWith((ref) async => const []),
      ],
    );
    addTearDown(container.dispose);
    container.read(selectedChildProvider.notifier).select('child-1');

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const DashboardPage()),
        GoRoute(
          path: '/profile',
          builder: (context, state) =>
              const Scaffold(body: Text('Profil test')),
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

    final logoLeft = tester.getTopLeft(find.byType(HifzuLogo)).dx;
    final chipFinder = find.byTooltip('Profil');
    final chipLeft = tester.getTopLeft(chipFinder).dx;
    final chipRight = tester.getTopRight(chipFinder).dx;
    expect(logoLeft, lessThan(chipLeft));
    expect(chipRight, lessThanOrEqualTo(344));
    expect(find.byType(HifzuStudentAvatar), findsOneWidget);

    await tester.tap(chipFinder);
    await tester.pumpAndSettle();

    expect(find.text('Profil test'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard can render with install banner', (tester) async {
    await binding.setSurfaceSize(const Size(390, 820));
    addTearDown(() => binding.setSurfaceSize(null));

    final pwaService = _FakePwaInstallService(
      const PwaInstallState(
        shouldShow: true,
        isInstalled: false,
        mode: PwaInstallMode.nativePrompt,
      ),
    );
    addTearDown(pwaService.dispose);

    await _pumpDashboard(tester, pwaService);

    expect(find.text('Pasang HIFZU di telefon anda'), findsOneWidget);
    expect(find.text('Pasang aplikasi'), findsOneWidget);
    expect(find.text('Nanti'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Nanti" hides install banner', (tester) async {
    await binding.setSurfaceSize(const Size(390, 820));
    addTearDown(() => binding.setSurfaceSize(null));

    final pwaService = _FakePwaInstallService(
      const PwaInstallState(
        shouldShow: true,
        isInstalled: false,
        mode: PwaInstallMode.nativePrompt,
      ),
    );
    addTearDown(pwaService.dispose);

    await _pumpDashboard(tester, pwaService);
    await tester.tap(find.text('Nanti'));
    await tester.pumpAndSettle();

    expect(pwaService.dismissCount, 1);
    expect(find.text('Pasang HIFZU di telefon anda'), findsNothing);
  });

  testWidgets('already installed mode hides install banner', (tester) async {
    await binding.setSurfaceSize(const Size(390, 820));
    addTearDown(() => binding.setSurfaceSize(null));

    final pwaService = _FakePwaInstallService(
      const PwaInstallState(shouldShow: false, isInstalled: true),
    );
    addTearDown(pwaService.dispose);

    await _pumpDashboard(tester, pwaService);

    expect(find.text('Pasang HIFZU di telefon anda'), findsNothing);
  });

  testWidgets('iOS fallback instruction renders', (tester) async {
    await binding.setSurfaceSize(const Size(390, 820));
    addTearDown(() => binding.setSurfaceSize(null));

    final pwaService = _FakePwaInstallService(
      const PwaInstallState(
        shouldShow: true,
        isInstalled: false,
        mode: PwaInstallMode.iosInstructions,
      ),
    );
    addTearDown(pwaService.dispose);

    await _pumpDashboard(tester, pwaService);
    await tester.tap(find.text('Pasang aplikasi'));
    await tester.pumpAndSettle();

    expect(find.text('Untuk pasang HIFZU:'), findsOneWidget);
    expect(find.text('Tekan butang Share'), findsOneWidget);
    expect(find.text('Pilih "Add to Home Screen"'), findsOneWidget);
    expect(find.text('Tekan Add'), findsOneWidget);
    expect(pwaService.installCount, 0);
  });
}

BoxDecoration _engineCardDecoration(WidgetTester tester, String label) {
  final card = tester.widget<AnimatedContainer>(
    find.byKey(ValueKey('dashboard-engine-card-$label')),
  );

  return card.decoration! as BoxDecoration;
}

Future<void> _pumpDashboard(
  WidgetTester tester,
  PwaInstallService pwaService,
) async {
  final container = ProviderContainer(
    overrides: [
      pwaInstallServiceProvider.overrideWithValue(pwaService),
      childrenProvider.overrideWith((ref) async => const [_longNameChild]),
      dashboardProvider('child-1').overrideWith(
        (ref) async => const DashboardSummary(
          totalXp: 25,
          currentStreak: 3,
          masteredAyahs: 2,
          memorizedAyahs: 4,
          dueMurajaah: 0,
        ),
      ),
      activeMissionProvider('child-1').overrideWith((ref) async => _mission),
      bankEntriesProvider('child-1').overrideWith((ref) async => _bankEntries),
    ],
  );
  addTearDown(container.dispose);
  container.read(selectedChildProvider.notifier).select('child-1');

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: DashboardPage()),
    ),
  );
  await tester.pumpAndSettle();
}

const _longNameChild = Child(
  id: 'child-1',
  name: 'Aisyah Nur Qurratu Ain',
  totalXp: 0,
  learningLevel: 'beginner',
);

const _secondChild = Child(
  id: 'child-2',
  name: 'Omar',
  totalXp: 0,
  learningLevel: 'beginner',
);

const _mission = Mission(
  id: 'mission-1',
  title: 'Misi An-Nas',
  status: 'active',
  surahs: [
    MissionSurah(
      surahId: 'surah-114',
      startAyah: 1,
      endAyah: 4,
      name: 'An-Nas',
    ),
  ],
);

final _bankEntries = [
  BankEntry(
    id: 'bank-1',
    status: 'memorized',
    ayahId: 'ayah-1',
    surahId: 'surah-114',
    surahNumber: 114,
    surahAyahCount: 6,
    ayahNumber: 1,
    ayahText: 'قل أعوذ برب الناس',
    surahName: 'An-Nas',
    surahNameArabic: 'الناس',
    nextRevisionAt: DateTime(2026, 6, 18),
  ),
  BankEntry(
    id: 'bank-2',
    status: 'mastered',
    ayahId: 'ayah-2',
    surahId: 'surah-114',
    surahNumber: 114,
    surahAyahCount: 6,
    ayahNumber: 2,
    ayahText: 'ملك الناس',
    surahName: 'An-Nas',
    surahNameArabic: 'الناس',
    nextRevisionAt: DateTime(2026, 6, 18),
  ),
];

final _multiSurahBankEntries = [
  ..._bankEntries,
  BankEntry(
    id: 'bank-3',
    status: 'memorized',
    ayahId: 'ayah-3',
    surahId: 'surah-113',
    surahNumber: 113,
    surahAyahCount: 5,
    ayahNumber: 1,
    ayahText: 'قل أعوذ برب الفلق',
    surahName: 'Al-Falaq',
    surahNameArabic: 'الفلق',
    nextRevisionAt: DateTime(2026, 6, 18),
  ),
];

String _profileChipLabel(String value) {
  final trimmed = value.trim();
  if (trimmed.characters.length <= 12) return trimmed;

  return '${trimmed.characters.take(12).toString().trimRight()}…';
}

class _FakePwaInstallService implements PwaInstallService {
  _FakePwaInstallService(this._state);

  final _controller = StreamController<PwaInstallState>.broadcast();
  PwaInstallState _state;
  int dismissCount = 0;
  int installCount = 0;

  @override
  PwaInstallState get state => _state;

  @override
  Stream<PwaInstallState> get changes => _controller.stream;

  @override
  Future<void> dismiss() async {
    dismissCount++;
    _state = const PwaInstallState.hidden();
    _controller.add(_state);
  }

  @override
  Future<PwaInstallResult> install() async {
    installCount++;
    _state = const PwaInstallState.hidden();
    _controller.add(_state);
    return PwaInstallResult.accepted;
  }

  void dispose() {
    _controller.close();
  }
}
