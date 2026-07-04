import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_controller.dart';
import 'package:hifzu_mobile/features/live_recitation/application/live_recitation_haptics.dart';
import 'package:hifzu_mobile/features/live_recitation/application/speech_audio_streamer.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_remote_data_source.dart';
import 'package:hifzu_mobile/features/live_recitation/data/datasources/live_stt_socket.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';
import 'package:record/record.dart';

void main() {
  test('feature flag blocks live route when false', () {
    final routes = buildAppRoutes(liveRecitationEnabled: false);

    expect(_containsPath(routes, AppRoutes.liveRecitation), isFalse);
  });

  test('live route exists when feature flag is enabled', () {
    final routes = buildAppRoutes(liveRecitationEnabled: true);

    expect(_containsPath(routes, AppRoutes.liveRecitation), isTrue);
  });

  testWidgets('page auto-starts without a manual start button', (tester) async {
    final harness = _WidgetHarness();
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrap(const _TestLivePage()));
    await tester.pump(); // fire addPostFrameCallback → start() called

    expect(find.text('Mula Live'), findsNothing);

    await _waitFor(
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
    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('page receives target data and hides pending ayah words', (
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
    expect(find.text('Baca ayat ini daripada ingatan.'), findsOneWidget);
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
    expect(find.text('Baca sambil melihat ayat.'), findsOneWidget);
    expect(find.text('قُلْ هُوَ'), findsOneWidget);
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('هُوَ'), findsOneWidget);
  });

  testWidgets('hafazan mode hides Quran text by default', (tester) async {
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
    expect(find.text('Baca ayat ini daripada ingatan.'), findsOneWidget);
    expect(find.text('قُلْ هُوَ'), findsNothing);
    expect(find.text('قُلْ'), findsNothing);
    expect(find.text('هُوَ'), findsNothing);
  });

  testWidgets('hafazan mode reveals memorized words as they are recited', (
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
    expect(find.text('•••'), findsNWidgets(3));

    harness.socket.emitFinalWords(['قُلْ']);
    await _flushMicrotasks();
    await tester.pump();
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('يَـٰٓأَيُّهَا'), findsNothing);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsNothing);
    expect(find.text('•••'), findsNWidgets(2));

    harness.socket.emitFinalWords(['يَـٰٓأَيُّهَا']);
    await _flushMicrotasks();
    await tester.pump();
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('يَـٰٓأَيُّهَا'), findsOneWidget);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsNothing);
    expect(find.text('•••'), findsOneWidget);

    harness.socket.emitFinalWords(['ٱلْكَـٰفِرُونَ']);
    await _flushMicrotasks();
    await tester.pump();
    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('يَـٰٓأَيُّهَا'), findsOneWidget);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsOneWidget);
    expect(find.text('•••'), findsNothing);
  });

  testWidgets('murajaah mode hides Quran text by default', (tester) async {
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
    expect(find.text('•••'), findsNWidgets(3));

    harness.socket.emitFinalWords(['قُلْ']);
    await _flushMicrotasks();
    await tester.pump();

    expect(find.text('قُلْ'), findsOneWidget);
    expect(find.text('يَـٰٓأَيُّهَا'), findsNothing);
    expect(find.text('ٱلْكَـٰفِرُونَ'), findsNothing);
    expect(find.text('•••'), findsNWidgets(2));
  });

  testWidgets('error state shows fallback button to batch Semak Bacaan', (
    tester,
  ) async {
    final harness = _WidgetHarness(credentialExpired: true);
    addTearDown(harness.dispose);

    await tester.pumpWidget(harness.wrap(const _TestLivePage()));
    await tester.pump();
    await _waitFor(
      () =>
          harness.container.read(liveRecitationControllerProvider).status ==
          LiveRecitationStatus.error,
    );
    await tester.pumpAndSettle();

    expect(find.text('Guna Semak Bacaan biasa'), findsOneWidget);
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
      socket = _FakeLiveSttSocketConnection(),
      haptics = _FakeLiveRecitationHaptics() {
    container = ProviderContainer(
      overrides: [
        liveSttRemoteDataSourceProvider.overrideWithValue(
          _FakeLiveSttRemoteDataSource(credentialExpired: credentialExpired),
        ),
        speechAudioStreamerProvider.overrideWithValue(
          SpeechAudioStreamer(recorder),
        ),
        liveSttSocketConnectorProvider.overrideWithValue(
          _FakeLiveSttSocketConnector(socket),
        ),
        liveRecitationHapticsProvider.overrideWithValue(haptics),
      ],
    );
  }

  late final ProviderContainer container;
  final _FakeLiveAudioRecorder recorder;
  final _FakeLiveSttSocketConnection socket;
  final _FakeLiveRecitationHaptics haptics;

  Widget wrap(Widget child) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: child),
    );
  }

  void dispose() => container.dispose();
}

Future<void> _waitFor(bool Function() condition, {int attempts = 50}) async {
  for (var i = 0; i < attempts; i++) {
    if (condition()) return;
    await Future<void>.microtask(() {});
  }
  throw StateError('Timed out waiting for condition.');
}

Future<void> _flushMicrotasks([int count = 10]) async {
  for (var i = 0; i < count; i++) {
    await Future<void>.microtask(() {});
  }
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
  Future<LiveSttCredential> createSession() async {
    return LiveSttCredential(
      wsUrl: 'wss://example.test/live',
      token: 'temporary-token',
      authorizationType: 'bearer',
      expiresAt: credentialExpired
          ? DateTime.now().subtract(const Duration(seconds: 1))
          : DateTime.now().add(const Duration(minutes: 1)),
      provider: 'deepgram',
      config: const {
        'encoding': 'linear16',
        'sample_rate': 16000,
        'channels': 1,
      },
    );
  }
}

class _FakeLiveSttSocketConnector implements LiveSttSocketConnector {
  const _FakeLiveSttSocketConnector(this.connection);

  final _FakeLiveSttSocketConnection connection;

  @override
  LiveSttSocketConnection connect(LiveSttCredential credential) => connection;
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
  Future<void> close() async => _controller.close();
}

class _FakeLiveRecitationHaptics implements LiveRecitationHaptics {
  @override
  Future<void> notifyMismatch() async {}
}

class _FakeLiveAudioRecorder implements LiveAudioRecorder {
  final _controller = StreamController<Uint8List>.broadcast();

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> startStream(RecordConfig config) async {
    return _controller.stream;
  }

  @override
  Future<String?> stop() async => null;

  @override
  void dispose() {}
}
