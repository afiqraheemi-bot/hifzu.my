import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_controller.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_haptics.dart';
import 'package:hifzu_mobile/features/live_recitation/application/speech_audio_streamer.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_remote_data_source.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_socket.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';
import 'package:record/record.dart';

void main() {
  test('live route is always registered', () {
    final routes = buildAppRoutes();

    expect(_containsPath(routes, AppRoutes.liveRecitation), isTrue);
  });

  testWidgets('page auto-starts without a manual start button', (tester) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrap(const _TestLivePage()));
    await tester.pump(); // fire addPostFrameCallback → start() called

    expect(find.text('Mula Live'), findsNothing);

    await _waitFor(
      tester,
      () =>
          harness.container.read(liveRecitationControllerProvider).status ==
          LiveRecitationStatus.listening,
    );
    await tester.pump();

    expect(
      harness.container.read(liveRecitationControllerProvider).isListening,
      isTrue,
    );
    expect(find.text('Mula Live'), findsNothing);
  });

  testWidgets('page shows result card when ayah completes', (tester) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrap(const _TestLivePage()));
    await tester.pump(); // fire addPostFrameCallback

    await _waitFor(
      tester,
      () =>
          harness.container.read(liveRecitationControllerProvider).status ==
          LiveRecitationStatus.listening,
    );
    await harness.socket.listenerReady;

    harness.socket.emitFinalWords(['قل', 'هو']);
    await _flushMicrotasks();

    final session = harness.container.read(liveRecitationControllerProvider);
    expect(
      session.status,
      LiveRecitationStatus.completed,
      reason:
          'status=${session.status}, error=${session.errorMessage}, '
          'results=${session.matchResults}',
    );
    await tester.pump();

    expect(find.text('Hasil Bacaan'), findsOneWidget);
    expect(find.text('Ketepatan'), findsOneWidget);
    expect(find.text('Ulang Bacaan'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('Semak sekarang completes partial hafazan without waiting', (
    tester,
  ) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Kafirun',
          ayahNumber: 1,
          targetText: 'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ',
          mode: LiveRecitationMode.hafazan,
        ),
      ),
    );
    await tester.pump();
    await harness.socket.listenerReady;

    harness.socket.emitFinalWords(['قُلْ']);
    await _flushMicrotasks();
    await tester.pump();

    expect(find.text('Semak sekarang'), findsOneWidget);
    expect(find.text('Hasil Bacaan'), findsNothing);

    await _tapButtonByLabel(tester, 'Semak sekarang');
    await _flushMicrotasks();
    await tester.pump();

    expect(
      harness.container.read(liveRecitationControllerProvider).status,
      LiveRecitationStatus.completed,
    );
    expect(find.text('Hasil Bacaan'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
  });

  testWidgets(
    'tapping Ulang Bacaan resets hafazan session to pending Quran words',
    (tester) async {
      final harness = _WidgetHarness();
      addTearDown(harness.dispose);

      await tester.pumpWidget(
        harness.wrap(
          const LiveRecitationPage(
            surahName: 'Al-Kafirun',
            ayahNumber: 1,
            targetText: 'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ',
            mode: LiveRecitationMode.hafazan,
          ),
        ),
      );
      await tester.pump();
      await harness.socket.listenerReady;

      harness.socket.emitFinalWords([
        'قُلْ',
        'يَـٰٓأَيُّهَا',
        'ٱلْكَـٰفِرُونَ',
      ]);
      await _flushMicrotasks();
      await tester.pump();

      expect(find.text('Hasil Bacaan'), findsOneWidget);
      expect(find.text('قُلْ'), findsOneWidget);
      expect(find.text('•••'), findsNothing);

      await _tapButtonByLabel(tester, 'Ulang Bacaan');
      await _flushMicrotasks();
      await _waitFor(
        tester,
        () =>
            harness.container.read(liveRecitationControllerProvider).status ==
            LiveRecitationStatus.listening,
        debugState: () => harness.container
            .read(liveRecitationControllerProvider)
            .status
            .name,
      );
      await tester.pump();

      final session = harness.container.read(liveRecitationControllerProvider);
      expect(session.status, LiveRecitationStatus.listening);
      expect(session.wordPointer, 0);
      expect(harness.recorder.startStreamCalls, 2);
      expect(find.text('Hasil Bacaan'), findsNothing);
      expect(find.text('قُلْ'), findsNothing);
      expect(find.text('يَـٰٓأَيُّهَا'), findsNothing);
      expect(find.text('ٱلْكَـٰفِرُونَ'), findsNothing);
      expect(find.text('•••'), findsNothing);
    },
  );

  testWidgets('tapping Ulang Bacaan keeps Mutalaah Quran text visible', (
    tester,
  ) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Ikhlas',
          ayahNumber: 1,
          targetText: 'قُلْ هُوَ',
          mode: LiveRecitationMode.mutalaah,
        ),
      ),
    );
    await tester.pump();
    await harness.socket.listenerReady;

    harness.socket.emitFinalWords(['قُلْ', 'هُوَ']);
    await _flushMicrotasks();
    await tester.pump();
    expect(find.text('Hasil Bacaan'), findsOneWidget);

    await _tapButtonByLabel(tester, 'Ulang Bacaan');
    await _flushMicrotasks();
    await _waitFor(
      tester,
      () =>
          harness.container.read(liveRecitationControllerProvider).status ==
          LiveRecitationStatus.listening,
      debugState: () =>
          harness.container.read(liveRecitationControllerProvider).status.name,
    );
    await tester.pump();

    final session = harness.container.read(liveRecitationControllerProvider);
    expect(session.status, LiveRecitationStatus.listening);
    expect(session.wordPointer, 0);
    expect(find.text('قُلْ هُوَ'), findsNothing);
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('هُوَ'), findsOneWidget);
  });

  testWidgets('top-left close exits live session directly to Home', (
    tester,
  ) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrapWithHomeRoute(const _TestLivePage()));
    await tester.pump();
    await harness.socket.listenerReady;

    await tester.tap(
      find.widgetWithIcon(IconButton, Icons.close_rounded).first,
    );
    await _flushMicrotasks();
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Home'), findsOneWidget);
    expect(find.byType(LiveRecitationPage), findsNothing);
  });

  testWidgets('top-left close with parent pops to parent, not dashboard', (
    tester,
  ) async {
    // BUG 2 regression: _exitToHome() was unconditionally doing context.go(dashboard).
    // After fix: Navigator.pop() when canPop() is true, else go(dashboard).
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrapWithPreviousRoute(
        const LiveRecitationPage(
          surahName: 'Al-Kawthar',
          ayahNumber: 1,
          targetText: 'إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ',
          mode: LiveRecitationMode.mutalaah,
        ),
        previousText: 'Mutalaah Ayah List',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Live'));
    await tester.pumpAndSettle(); // complete GoRouter navigation animation
    await harness.socket.listenerReady;

    await tester.tap(
      find.widgetWithIcon(IconButton, Icons.close_rounded).first,
    );
    await _flushMicrotasks();
    await tester.pumpAndSettle();

    expect(find.text('Mutalaah Ayah List'), findsOneWidget);
    expect(find.text('Dashboard Home'), findsNothing);
    expect(find.byType(LiveRecitationPage), findsNothing);
  });

  testWidgets('Selesai exits live result directly to Home', (tester) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrapWithHomeRoute(const _TestLivePage()));
    await tester.pump();
    await harness.socket.listenerReady;

    harness.socket.emitFinalWords(['قل', 'هو']);
    await _flushMicrotasks();
    await tester.pump();

    expect(find.text('Selesai'), findsOneWidget);

    await _tapButtonByLabel(tester, 'Selesai');
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Home'), findsOneWidget);
    expect(find.byType(LiveRecitationPage), findsNothing);
  });

  testWidgets('Mutalaah Selesai returns to previous ayah list', (tester) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrapWithPreviousRoute(
        const LiveRecitationPage(
          surahName: 'Al-Ikhlas',
          ayahNumber: 1,
          targetText: 'قُلْ هُوَ',
          mode: LiveRecitationMode.mutalaah,
        ),
        previousText: 'Mutalaah Ayah List',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Live'));
    await tester.pump();
    await harness.socket.listenerReady;

    harness.socket.emitFinalWords(['قل', 'هو']);
    await _flushMicrotasks();
    await tester.pump();

    await _tapButtonByLabel(tester, 'Selesai');
    await tester.pumpAndSettle();

    expect(find.text('Mutalaah Ayah List'), findsOneWidget);
    expect(find.text('Dashboard Home'), findsNothing);
    expect(find.byType(LiveRecitationPage), findsNothing);
  });

  testWidgets('Murajaah Selesai still pops to caller with accuracy', (
    tester,
  ) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrapWithPreviousRoute(
        const LiveRecitationPage(
          surahName: 'Al-Ikhlas',
          ayahNumber: 1,
          targetText: 'قُلْ هُوَ',
          mode: LiveRecitationMode.murajaah,
        ),
        previousText: 'Murajaah Caller',
        showPopResult: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Live'));
    await tester.pump();
    await harness.socket.listenerReady;

    harness.socket.emitFinalWords(['قل', 'هو']);
    await _flushMicrotasks();
    await tester.pump();

    await _tapButtonByLabel(tester, 'Selesai');
    await tester.pumpAndSettle();

    expect(find.text('Murajaah Caller'), findsOneWidget);
    expect(find.text('Result: accuracy:100'), findsOneWidget);
    expect(find.byType(LiveRecitationPage), findsNothing);
  });

  testWidgets('page receives target data and shows one live Quran display', (
    tester,
  ) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Ikhlas',
          ayahNumber: 1,
          targetText: 'قُلْ هُوَ',
          mode: LiveRecitationMode.murajaah,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Al-Ikhlas · Ayah 1'), findsOneWidget);
    expect(find.text('Murajaah'), findsOneWidget);
    expect(
      find.text('Baca daripada ingatan. Ayat akan muncul seiring bacaan.'),
      findsOneWidget,
    );
    expect(find.text('قُلْ هُوَ'), findsNothing);
    expect(find.text('قُلْ'), findsNothing);
    expect(find.text('هُوَ'), findsNothing);
  });

  testWidgets('mutalaah mode shows Quran text openly', (tester) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Ikhlas',
          ayahNumber: 1,
          targetText: 'قُلْ هُوَ',
          mode: LiveRecitationMode.mutalaah,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Mutalaah'), findsOneWidget);
    expect(
      find.text(
        'Baca dengan tenang. Warna perkataan akan berubah seiring bacaan.',
      ),
      findsOneWidget,
    );
    expect(find.text('قُلْ هُوَ'), findsNothing);
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('هُوَ'), findsOneWidget);
  });

  testWidgets('live Quran display preserves waqaf signs visually', (
    tester,
  ) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Baqarah',
          ayahNumber: 2,
          targetText: 'ذَٰلِكَ ٱلْكِتَٰبُ لَا رَيْبَ ۛ فِيهِ',
          mode: LiveRecitationMode.mutalaah,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('رَيْبَ ۛ'), findsNothing);
    expect(find.text('رَيْبَ'), findsOneWidget);
    expect(find.text('ۛ'), findsOneWidget);
    expect(find.text('فِيهِ'), findsOneWidget);
  });

  testWidgets('hafazan mode hides Quran words until recited', (tester) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Ikhlas',
          ayahNumber: 1,
          targetText: 'قُلْ هُوَ',
          mode: LiveRecitationMode.hafazan,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Hafazan'), findsOneWidget);
    expect(
      find.text('Baca daripada ingatan. Ayat akan muncul seiring bacaan.'),
      findsOneWidget,
    );
    expect(find.text('قُلْ هُوَ'), findsNothing);
    expect(find.text('قُلْ'), findsNothing);
    expect(find.text('هُوَ'), findsNothing);
  });

  testWidgets('hafazan mode updates word states as they are recited', (
    tester,
  ) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Kafirun',
          ayahNumber: 1,
          targetText: 'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ',
          mode: LiveRecitationMode.hafazan,
        ),
      ),
    );
    await tester.pump();
    await harness.socket.listenerReady;

    expect(find.text('قُلْ'), findsNothing);
    expect(find.text('يَـٰٓأَيُّهَا'), findsNothing);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsNothing);
    expect(find.text('•••'), findsNothing);

    harness.socket.emitFinalWords(['قُلْ']);
    await _flushMicrotasks();
    await tester.pump();
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('يَـٰٓأَيُّهَا'), findsNothing);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsNothing);
    expect(find.text('•••'), findsNothing);

    harness.socket.emitFinalWords(['يَـٰٓأَيُّهَا']);
    await _flushMicrotasks();
    await tester.pump();
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('يَـٰٓأَيُّهَا'), findsOneWidget);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsNothing);
    expect(find.text('•••'), findsNothing);

    harness.socket.emitFinalWords(['ٱلْكَـٰفِرُونَ']);
    await _flushMicrotasks();
    await tester.pump();
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('يَـٰٓأَيُّهَا'), findsOneWidget);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsOneWidget);
    expect(find.text('•••'), findsNothing);
  });

  testWidgets('murajaah mode hides Quran words until recited', (tester) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Ikhlas',
          ayahNumber: 1,
          targetText: 'قُلْ هُوَ',
          mode: LiveRecitationMode.murajaah,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Murajaah'), findsOneWidget);
    expect(find.text('قُلْ هُوَ'), findsNothing);
    expect(find.text('قُلْ'), findsNothing);
    expect(find.text('هُوَ'), findsNothing);
  });

  testWidgets('murajaah mode reveals confirmed words like hafazan', (
    tester,
  ) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      harness.wrap(
        const LiveRecitationPage(
          surahName: 'Al-Kafirun',
          ayahNumber: 1,
          targetText: 'قُلْ يَـٰٓأَيُّهَا ٱلْكَـٰفِرُونَ',
          mode: LiveRecitationMode.murajaah,
        ),
      ),
    );
    await tester.pump();
    await harness.socket.listenerReady;

    expect(find.text('قُلْ'), findsNothing);
    expect(find.text('•••'), findsNothing);

    harness.socket.emitFinalWords(['قُلْ']);
    await _flushMicrotasks();
    await tester.pump();

    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('يَـٰٓأَيُّهَا'), findsNothing);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsNothing);
    expect(find.text('•••'), findsNothing);
  });

  testWidgets('error state offers live retry without legacy fallback', (
    tester,
  ) async {
    final harness = _WidgetHarness(credentialExpired: true);
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrap(const _TestLivePage()));
    await tester.pump();
    await _waitFor(
      tester,
      () =>
          harness.container.read(liveRecitationControllerProvider).status ==
          LiveRecitationStatus.error,
    );
    await tester.pumpAndSettle();

    expect(find.text('Cuba semula'), findsOneWidget);
    expect(find.text('Guna Semak Bacaan biasa'), findsNothing);
  });
}

class _TestLivePage extends StatelessWidget {
  const _TestLivePage();

  @override
  Widget build(BuildContext context) {
    return const LiveRecitationPage(
      surahName: 'Al-Ikhlas',
      ayahNumber: 1,
      targetText: 'قُلْ هُوَ',
    );
  }
}

class _WidgetHarness {
  _WidgetHarness({bool credentialExpired = false})
    : recorder = _FakeLiveAudioRecorder(),
      socketConnector = _FakeLiveSttSocketConnector(),
      haptics = _FakeLiveRecitationHaptics() {
    container = ProviderContainer(
      overrides: [
        liveSttRemoteDataSourceProvider.overrideWithValue(
          _FakeLiveSttRemoteDataSource(credentialExpired: credentialExpired),
        ),
        speechAudioStreamerProvider.overrideWithValue(
          SpeechAudioStreamer(recorder),
        ),
        liveSttSocketConnectorProvider.overrideWithValue(socketConnector),
        liveRecitationHapticsProvider.overrideWithValue(haptics),
      ],
    );
  }

  late final ProviderContainer container;
  final _FakeLiveAudioRecorder recorder;
  final _FakeLiveSttSocketConnector socketConnector;
  final _FakeLiveRecitationHaptics haptics;

  _FakeLiveSttSocketConnection get socket => socketConnector.current;

  Widget wrap(Widget child) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: child),
    );
  }

  Widget wrapWithHomeRoute(Widget child) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => child),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, _) => const Scaffold(body: Text('Dashboard Home')),
        ),
      ],
    );
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  Widget wrapWithPreviousRoute(
    Widget child, {
    required String previousText,
    bool showPopResult = false,
  }) {
    final result = ValueNotifier<String?>(null);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Column(
              children: [
                Text(previousText),
                if (showPopResult)
                  ValueListenableBuilder<String?>(
                    valueListenable: result,
                    builder: (_, value, _) => Text('Result: ${value ?? '-'}'),
                  ),
                ElevatedButton(
                  onPressed: () async {
                    final popResult = await context.push<String>(
                      AppRoutes.liveRecitation,
                    );
                    result.value = popResult;
                  },
                  child: const Text('Open Live'),
                ),
              ],
            ),
          ),
        ),
        GoRoute(path: AppRoutes.liveRecitation, builder: (_, _) => child),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, _) => const Scaffold(body: Text('Dashboard Home')),
        ),
      ],
    );
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  void dispose() => container.dispose();
}

Future<void> _waitFor(
  WidgetTester tester,
  bool Function() condition, {
  int attempts = 50,
  String Function()? debugState,
}) async {
  for (var i = 0; i < attempts; i++) {
    if (condition()) return;
    await tester.pump();
  }
  final suffix = debugState == null ? '' : ' Last state: ${debugState()}.';
  throw StateError('Timed out waiting for condition.$suffix');
}

Future<void> _flushMicrotasks([int count = 10]) async {
  for (var i = 0; i < count; i++) {
    await Future<void>.microtask(() {});
  }
}

Future<void> _tapButtonByLabel(WidgetTester tester, String label) async {
  final button = find.widgetWithText(HifzuButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

bool _containsPath(List<RouteBase> routes, String path) {
  for (final route in routes) {
    if (route is GoRoute && route.path == path) return true;
    if (route is GoRoute && _containsPath(route.routes, path)) return true;
    if (route is StatefulShellRoute) {
      for (final branch in route.branches) {
        if (_containsPath(branch.routes, path)) return true;
      }
    }
  }
  return false;
}

class _FakeLiveSttRemoteDataSource implements LiveSttRemoteDataSource {
  const _FakeLiveSttRemoteDataSource({this.credentialExpired = false});

  final bool credentialExpired;

  @override
  Future<LiveSttCredential> createSession({
    required int sampleRate,
    int channels = 1,
    String encoding = 'linear16',
  }) async {
    return LiveSttCredential(
      wsUrl: 'wss://example.test/live',
      token: 'temporary-token',
      authorizationType: 'bearer',
      expiresAt: credentialExpired
          ? DateTime.now().subtract(const Duration(seconds: 1))
          : DateTime.now().add(const Duration(minutes: 1)),
      provider: 'deepgram',
      config: {
        'encoding': encoding,
        'sample_rate': sampleRate,
        'channels': channels,
      },
    );
  }
}

class _FakeLiveSttSocketConnector implements LiveSttSocketConnector {
  _FakeLiveSttSocketConnector();

  final connections = <_FakeLiveSttSocketConnection>[];

  _FakeLiveSttSocketConnection get current => connections.last;

  @override
  LiveSttSocketConnection connect(LiveSttCredential credential) {
    final connection = _FakeLiveSttSocketConnection();
    connections.add(connection);
    return connection;
  }
}

class _FakeLiveSttSocketConnection implements LiveSttSocketConnection {
  _FakeLiveSttSocketConnection() {
    _controller = StreamController<dynamic>.broadcast(
      onListen: () {
        if (!_listenerReady.isCompleted) {
          _listenerReady.complete();
        }
      },
    );
  }

  late final StreamController<dynamic> _controller;
  final _listenerReady = Completer<void>();
  int _nextWordIndex = 0;
  int closeCalls = 0;

  Future<void> get listenerReady => _listenerReady.future;

  void emitFinalWords(List<String> words) {
    final startIndex = _nextWordIndex;
    _nextWordIndex += words.length;
    _controller.add(
      jsonEncode({
        'is_final': true,
        'channel': {
          'alternatives': [
            {
              'transcript': words.join(' '),
              'words': [
                for (final entry in words.asMap().entries)
                  {
                    'word': entry.value,
                    'start': (startIndex + entry.key) * 0.3,
                    'end': (startIndex + entry.key) * 0.3 + 0.2,
                    'confidence': 0.95,
                  },
              ],
            },
          ],
        },
      }),
    );
  }

  @override
  Stream<dynamic> get stream => _controller.stream;

  @override
  void sendAudio(Uint8List chunk) {}

  @override
  void sendKeepAlive() {}

  @override
  void sendCloseStream() {}

  @override
  Future<void> close() async {
    closeCalls++;
    await _controller.close();
  }
}

class _FakeLiveRecitationHaptics implements LiveRecitationHaptics {
  @override
  Future<void> notifyMismatch() async {}
}

class _FakeLiveAudioRecorder implements LiveAudioRecorder {
  final _controller = StreamController<Uint8List>.broadcast();
  int startStreamCalls = 0;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> startStream(RecordConfig config) async {
    startStreamCalls++;
    return _controller.stream;
  }

  @override
  Future<String?> stop() async => null;

  @override
  void dispose() {}
}
