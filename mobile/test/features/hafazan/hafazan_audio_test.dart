import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/hafazan_page.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_args.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:just_audio/just_audio.dart';

// ---------------------------------------------------------------------------
// Fake audio player — records calls without hitting the platform channel.
// ---------------------------------------------------------------------------

class _FakeAudioPlayer implements AudioPlayer {
  String? lastSetUrl;
  int stopCallCount = 0;
  int disposeCallCount = 0;

  @override
  Future<void> stop() async {
    stopCallCount++;
  }

  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    dynamic tag,
    Duration? initialPosition,
    bool preload = true,
  }) async {
    lastSetUrl = url;
    return null;
  }

  @override
  Future<void> play() async {}

  @override
  Future<void> dispose() async {
    disposeCallCount++;
  }

  // Unused members — delegate to throw so test failures are obvious.
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} not implemented in _FakeAudioPlayer',
  );
}

// ---------------------------------------------------------------------------
// Fake flow controller — returns a preset state and delegates mutations to
// the real HafazanFlowController methods (which only touch local state).
// ---------------------------------------------------------------------------

const _ayah1 = Ayah(
  id: 'ayah-1',
  number: 1,
  text: 'بِسۡمِ ٱللَّهِ',
  audioUrl: 'https://audio.example/1',
);
const _ayah2 = Ayah(
  id: 'ayah-2',
  number: 2,
  text: 'ٱلۡحَمۡدُ لِلَّهِ',
  audioUrl: 'https://audio.example/2',
);

final _twoAyahState = HafazanFlowState(
  mission: const Mission(
    id: 'm1',
    title: 'Test Mission',
    status: 'active',
    surahs: [
      MissionSurah(surahId: 's1', startAyah: 1, endAyah: 2, name: 'Al-Fatihah'),
    ],
  ),
  session: const HafazanSession(
    id: 'session-1',
    status: 'in_progress',
    xpEarned: 0,
    startAyah: 1,
    endAyah: 2,
    repetitions: 0,
  ),
  attempts: const [
    HafazanAttemptDraft(ayah: _ayah1),
    HafazanAttemptDraft(ayah: _ayah2),
  ],
  startedAt: DateTime(2026, 6, 1),
);

class _FakeFlowController extends HafazanFlowController {
  _FakeFlowController(this._initial);
  final HafazanFlowState _initial;

  @override
  Future<HafazanFlowState> build() async => _initial;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Widget _buildPage(
  _FakeAudioPlayer fakePlayer,
  HafazanFlowState initialState, {
  String initialLocation = '/',
  String? livePopsWithResult,
}) {
  final overrides = [
    hafazanFlowControllerProvider.overrideWith(
      () => _FakeFlowController(initialState),
    ),
    hafazanAudioPlayerProvider.overrideWithValue(fakePlayer),
  ];

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/parent',
        builder: (context, _) => Scaffold(
          body: Column(
            children: [
              const Text('Hafazan Parent'),
              ElevatedButton(
                onPressed: () => context.push('/hafazan-session'),
                child: const Text('Open Hafazan'),
              ),
            ],
          ),
        ),
      ),
      GoRoute(path: '/', builder: (_, _) => const HafazanPage()),
      GoRoute(path: '/hafazan-session', builder: (_, _) => const HafazanPage()),
      GoRoute(
        path: AppRoutes.liveRecitation,
        builder: (context, state) {
          if (livePopsWithResult != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.pop(livePopsWithResult);
            });
            return const SizedBox.shrink();
          }
          final extra = LiveRecitationArgs.fromExtra(state.extra);
          return Scaffold(
            body: Column(
              children: [
                const Text('Live Recitation Route'),
                Text(extra.targetText),
                Text(extra.surahName ?? ''),
                Text('Ayah ${extra.ayahNumber}'),
                Text(extra.mode.name),
                Text('Has next ${extra.hasNextAyah}'),
              ],
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, _) => const Scaffold(body: Text('Dashboard Home')),
      ),
    ],
  );
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(routerConfig: router),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  testWidgets(
    'Hafazan primary actions stack vertically above secondary actions',
    (tester) async {
      final fakePlayer = _FakeAudioPlayer();
      await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
      await tester.pumpAndSettle();

      // All four controls are present.
      expect(find.text('Dengar'), findsOneWidget);
      expect(find.text('Sembunyikan ayat'), findsOneWidget);
      expect(find.text('Ulang · 0'), findsOneWidget);
      expect(find.text('Semak Bacaan'), findsOneWidget);
      expect(find.byType(QuranText), findsOneWidget);

      // Primary actions use canonical HIFZU buttons (full-width, stacked).
      final dengarButton = tester.widget<HifzuButton>(
        find.widgetWithText(HifzuButton, 'Dengar'),
      );
      final semakButton = tester.widget<HifzuButton>(
        find.widgetWithText(HifzuButton, 'Semak Bacaan'),
      );
      expect(dengarButton.variant, HifzuButtonVariant.outline);
      expect(semakButton.variant, HifzuButtonVariant.primary);

      // Secondary actions use ghost HIFZU buttons (reduced visual weight).
      final ulangButton = tester.widget<HifzuButton>(
        find.widgetWithText(HifzuButton, 'Ulang · 0'),
      );
      expect(ulangButton.variant, HifzuButtonVariant.ghost);

      // Semak Bacaan is the main action and appears above Dengar.
      final dengarTop = tester
          .getTopLeft(find.widgetWithText(HifzuButton, 'Dengar'))
          .dy;
      final semakTop = tester
          .getTopLeft(find.widgetWithText(HifzuButton, 'Semak Bacaan'))
          .dy;
      expect(semakTop, lessThan(dengarTop));

      // Secondary controls appear below the primary actions.
      final ulangTop = tester
          .getTopLeft(find.widgetWithText(HifzuButton, 'Ulang · 0'))
          .dy;
      expect(ulangTop, greaterThan(semakTop));
    },
  );

  testWidgets('Hafazan action grid works on narrow mobile widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Dengar'), findsOneWidget);
    expect(find.text('Sembunyikan ayat'), findsOneWidget);
    expect(find.text('Ulang · 0'), findsOneWidget);
    expect(find.text('Semak Bacaan'), findsOneWidget);
  });

  testWidgets('Semak Bacaan opens Live Recitation for the current ayah', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text('Live Recitation Route'), findsOneWidget);
    expect(find.text(_ayah1.text), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('Ayah 1'), findsOneWidget);
    expect(find.text('hafazan'), findsOneWidget);
    expect(find.text('Has next true'), findsOneWidget);
    expect(find.text('Mula Rakam'), findsNothing);
  });

  testWidgets('Live Recitation next result advances Hafazan to next ayah', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(
      _buildPage(
        fakePlayer,
        _twoAyahState,
        livePopsWithResult: '${LiveRecitationPage.nextResultPrefix}82',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text(_ayah2.text), findsOneWidget);
    expect(find.text('Test Mission'), findsOneWidget);
    expect(find.text('Ayat 2 daripada 2'), findsOneWidget);
  });

  testWidgets('Live Recitation accuracy result marks Hafazan without leaving', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(
      _buildPage(fakePlayer, _twoAyahState, livePopsWithResult: 'accuracy:82'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text('Live Recitation Route'), findsNothing);
    expect(find.text(_ayah1.text), findsOneWidget);
    expect(find.text('Test Mission'), findsOneWidget);
    expect(find.text('Ayat 1 daripada 2'), findsOneWidget);

    await tester.tap(find.text('Ayat seterusnya'));
    await tester.pumpAndSettle();

    expect(find.text(_ayah2.text), findsOneWidget);
    expect(find.text('Test Mission'), findsOneWidget);
    expect(find.text('Ayat 2 daripada 2'), findsOneWidget);
  });

  testWidgets('Moving to next ayah changes Live Recitation target', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saya ingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayat seterusnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text('Live Recitation Route'), findsOneWidget);
    expect(find.text(_ayah2.text), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('Ayah 2'), findsOneWidget);
    expect(find.text('hafazan'), findsOneWidget);
  });

  testWidgets('Repeat count updates correctly in the action grid', (
    tester,
  ) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    expect(find.text('Ulang · 0'), findsOneWidget);
    await tester.tap(find.text('Ulang · 0'));
    await tester.pumpAndSettle();

    expect(find.text('Ulang · 1'), findsOneWidget);
    expect(fakePlayer.lastSetUrl, 'https://audio.example/1');
  });

  testWidgets('Listen after moving to ayah 2 plays ayah 2 audio, not ayah 1', (
    tester,
  ) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    // Tap Listen on ayah 1.
    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();
    expect(fakePlayer.lastSetUrl, 'https://audio.example/1');

    // Mark recall so "next" button is enabled, then advance to ayah 2.
    await tester.tap(find.text('Saya ingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayat seterusnya'));
    await tester.pumpAndSettle();

    // Tap Listen on ayah 2 — must use ayah 2's URL.
    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();
    expect(fakePlayer.lastSetUrl, 'https://audio.example/2');
  });

  testWidgets('Moving to the next ayah stops any in-progress audio', (
    tester,
  ) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    // Start playback on ayah 1.
    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();
    final stopCountAfterListen = fakePlayer.stopCallCount;

    // Advance to ayah 2 — the ref.listen callback must call stop().
    await tester.tap(find.text('Saya ingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayat seterusnya'));
    await tester.pumpAndSettle();

    expect(
      fakePlayer.stopCallCount,
      greaterThan(stopCountAfterListen),
      reason: 'stop() must be called when currentIndex changes',
    );
  });

  testWidgets(
    'Repeat (Ulang) replays the current ayah, not the previously listened one',
    (tester) async {
      final fakePlayer = _FakeAudioPlayer();
      await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
      await tester.pumpAndSettle();

      // Repeat on ayah 1.
      await tester.tap(find.textContaining('Ulang'));
      await tester.pumpAndSettle();
      expect(fakePlayer.lastSetUrl, 'https://audio.example/1');

      // Navigate to ayah 2.
      await tester.tap(find.text('Saya ingat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ayat seterusnya'));
      await tester.pumpAndSettle();

      // Repeat on ayah 2 — must use ayah 2's URL, not ayah 1's.
      await tester.tap(find.textContaining('Ulang'));
      await tester.pumpAndSettle();
      expect(fakePlayer.lastSetUrl, 'https://audio.example/2');
    },
  );

  testWidgets('Leaving the Hafazan page stops session audio', (tester) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();
    final stopCountAfterListen = fakePlayer.stopCallCount;

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();

    expect(fakePlayer.stopCallCount, greaterThan(stopCountAfterListen));
  });

  testWidgets('Dengar does not increment repeat count', (tester) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    expect(find.text('Ulang · 0'), findsOneWidget);

    await tester.tap(find.text('Dengar'));
    await tester.pumpAndSettle();

    // Counter must not have changed after Dengar.
    expect(find.text('Ulang · 0'), findsOneWidget);
    expect(fakePlayer.lastSetUrl, 'https://audio.example/1');
  });

  testWidgets('Perlu latihan enables Ayat seterusnya', (tester) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    final nextButton = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Ayat seterusnya'),
    );
    expect(nextButton.onPressed, isNull);

    await tester.tap(find.text('Belum ingat'));
    await tester.pumpAndSettle();

    final nextButtonAfter = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Ayat seterusnya'),
    );
    expect(nextButtonAfter.onPressed, isNotNull);
  });

  testWidgets('Saya ingat enables Ayat seterusnya', (tester) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    final nextButton = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Ayat seterusnya'),
    );
    expect(nextButton.onPressed, isNull);

    await tester.tap(find.text('Saya ingat'));
    await tester.pumpAndSettle();

    final nextButtonAfter = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Ayat seterusnya'),
    );
    expect(nextButtonAfter.onPressed, isNotNull);
  });

  testWidgets('Next ayah resets selected recall state', (tester) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saya ingat'));
    await tester.pumpAndSettle();

    // Saya ingat shows as primary HIFZU button when selected.
    final selectedRecall = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Saya ingat'),
    );
    expect(selectedRecall.variant, HifzuButtonVariant.primary);

    await tester.tap(find.text('Ayat seterusnya'));
    await tester.pumpAndSettle();

    // On next ayah, neither recall option is selected — both are outline buttons.
    final resetRemembered = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Saya ingat'),
    );
    final resetNeedsWork = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Belum ingat'),
    );
    expect(resetRemembered.variant, HifzuButtonVariant.outline);
    expect(resetNeedsWork.variant, HifzuButtonVariant.outline);
    expect(find.text('Pilih tahap hafalan untuk teruskan.'), findsOneWidget);
  });

  testWidgets('Final ayah shows Selesai Hafazan button', (tester) async {
    final finalAyahState = HafazanFlowState(
      mission: _twoAyahState.mission,
      session: _twoAyahState.session,
      attempts: const [HafazanAttemptDraft(ayah: _ayah1)],
      startedAt: _twoAyahState.startedAt,
    );

    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, finalAyahState));
    await tester.pumpAndSettle();

    expect(find.text('Selesai Hafazan'), findsOneWidget);
    expect(find.text('Ayat seterusnya'), findsNothing);
  });

  testWidgets('close exits Hafazan session directly to Home', (tester) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(_buildPage(fakePlayer, _twoAyahState));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Home'), findsOneWidget);
    expect(find.byType(HafazanPage), findsNothing);
  });

  testWidgets('close returns Hafazan session to previous page when pushed', (
    tester,
  ) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(
      _buildPage(fakePlayer, _twoAyahState, initialLocation: '/parent'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Hafazan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(find.text('Hafazan Parent'), findsOneWidget);
    expect(find.byType(HafazanPage), findsNothing);
    expect(find.text('Dashboard Home'), findsNothing);
  });
}
