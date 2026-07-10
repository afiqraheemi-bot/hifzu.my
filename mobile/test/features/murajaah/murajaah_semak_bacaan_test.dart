import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/arabic_speech_recognizer.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_args.dart';
import 'package:hifzu_mobile/features/murajaah/data/repositories/murajaah_repository_impl.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/murajaah_due_entry.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/revision_session.dart';
import 'package:hifzu_mobile/features/murajaah/domain/repositories/murajaah_repository.dart';
import 'package:hifzu_mobile/features/murajaah/presentation/pages/murajaah_session_page.dart';

// ---------------------------------------------------------------------------
// Domain data
// ---------------------------------------------------------------------------

final _dueEntry = MurajaahDueEntry(
  id: 'bank-1',
  ayahId: 'ayah-1',
  surahId: 'surah-112',
  ayahNumber: 1,
  ayahText: 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ',
  surahName: 'Al-Ikhlas',
  surahNameArabic: 'الإخلاص',
  nextRevisionAt: DateTime(2026, 6, 28),
);

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeMurajaahRepository implements MurajaahRepository {
  @override
  Future<List<MurajaahDueEntry>> getDue(String childId) async => [_dueEntry];

  @override
  Future<List<RevisionSession>> getSessions(String childId) async => const [];

  @override
  Future<RevisionSession> createSession({
    required String childId,
    required String surahId,
    required int startAyah,
    required int endAyah,
    String murajaahType = 'scheduled',
  }) async => const RevisionSession(
    id: 'murajaah-session-1',
    status: 'scheduled',
    type: 'manual',
  );

  @override
  Future<RevisionSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) async => const RevisionSession(
    id: 'murajaah-session-1',
    status: 'completed',
    type: 'manual',
    xpEarned: 5,
    accuracyScore: 100,
  );
}

class _FakeSpeechRecognizer implements ArabicSpeechRecognizer {
  _FakeSpeechRecognizer(this._transcript);
  final String _transcript;

  @override
  RecitationSpeechMetadata? get lastMetadata => null;

  @override
  Future<String> listen() async => _transcript;

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}

class _FakeAudioRecorder implements RecitationAudioRecorder {
  @override
  Future<void> start() async => throw StateError('no mic in tests');
  @override
  Future<RecordedRecitationAudio?> stop() async => null;
  @override
  Future<void> cancel() async {}
}

// ---------------------------------------------------------------------------
// Test helper
// ---------------------------------------------------------------------------

Widget _buildPage({
  String initialLocation = '/',
  _FakeMurajaahRepository? murajaahRepo,
  ArabicSpeechRecognizer? speechRecognizer,
  String?
  livePopsWithResult, // when set, fake live route immediately pops with this result
}) {
  final repo = murajaahRepo ?? _FakeMurajaahRepository();
  final container = ProviderContainer(
    overrides: [
      murajaahRepositoryProvider.overrideWithValue(repo),
      arabicSpeechRecognizerProvider.overrideWithValue(
        speechRecognizer ?? _FakeSpeechRecognizer('قُلۡ هُوَ ٱللَّهُ أَحَدٌ'),
      ),
      recitationAudioRecorderProvider.overrideWithValue(_FakeAudioRecorder()),
    ],
  );
  container.read(selectedChildProvider.notifier).select('child-1');

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/parent',
        builder: (context, _) => Scaffold(
          body: Column(
            children: [
              const Text('Murajaah Parent'),
              ElevatedButton(
                onPressed: () => context.push('/murajaah-flow'),
                child: const Text('Open Murajaah'),
              ),
            ],
          ),
        ),
      ),
      GoRoute(path: '/', builder: (_, _) => const MurajaahSessionPage()),
      GoRoute(
        path: '/murajaah-flow',
        builder: (_, _) => const MurajaahSessionPage(),
      ),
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
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: router),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  testWidgets('MurajaahSessionPage renders Semak Bacaan button', (
    tester,
  ) async {
    await tester.pumpWidget(_buildPage());
    await tester.pumpAndSettle();

    final semakButton = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Semak Bacaan'),
    );
    expect(semakButton.variant, HifzuButtonVariant.primary);
    expect(find.text('Semak Bacaan'), findsOneWidget);
  });

  testWidgets('tapping Semak Bacaan routes to Live Recitation', (tester) async {
    await tester.pumpWidget(_buildPage());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text('Live Recitation Route'), findsOneWidget);
    expect(find.text(_dueEntry.ayahText), findsOneWidget);
    expect(find.text('Al-Ikhlas'), findsOneWidget);
    expect(find.text('Ayah 1'), findsOneWidget);
    expect(find.text('murajaah'), findsOneWidget);
    expect(find.text('Mula Rakam'), findsNothing);
  });

  testWidgets('manual recall buttons work without Semak Bacaan', (
    tester,
  ) async {
    await tester.pumpWidget(_buildPage());
    await tester.pumpAndSettle();

    // Before marking recall, the advance button is disabled.
    final before = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Selesai semakan'),
    );
    expect(before.onPressed, isNull);

    // Tap 'Saya ingat' in the manual section.
    await tester.tap(find.widgetWithText(HifzuButton, 'Saya ingat').first);
    await tester.pump();

    // After marking, the advance button is enabled.
    final after = tester.widget<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Selesai semakan'),
    );
    expect(after.onPressed, isNotNull);
  });

  testWidgets('close exits Murajaah session directly to Home', (tester) async {
    await tester.pumpWidget(_buildPage());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Home'), findsOneWidget);
    expect(find.byType(MurajaahSessionPage), findsNothing);
  });

  testWidgets('close returns Murajaah session to previous page when pushed', (
    tester,
  ) async {
    await tester.pumpWidget(_buildPage(initialLocation: '/parent'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Murajaah'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(find.text('Murajaah Parent'), findsOneWidget);
    expect(find.byType(MurajaahSessionPage), findsNothing);
    expect(find.text('Dashboard Home'), findsNothing);
  });

  testWidgets(
    'Semak Bacaan uses Live Recitation as primary and batch sheet is not shown',
    (tester) async {
      await tester.pumpWidget(_buildPage());
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
      await tester.pumpAndSettle();

      expect(find.text('Live Recitation Route'), findsOneWidget);
      expect(find.text('murajaah'), findsOneWidget);
      expect(find.text('Mula Rakam'), findsNothing);
    },
  );

  testWidgets(
    'live accuracy >= 75 auto-marks recall true and enables advance button',
    (tester) async {
      await tester.pumpWidget(_buildPage(livePopsWithResult: 'accuracy:80'));
      await tester.pumpAndSettle();

      // Advance button is disabled before recall is marked.
      expect(
        tester
            .widget<HifzuButton>(
              find.widgetWithText(HifzuButton, 'Selesai semakan'),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
      await tester.pumpAndSettle(); // live route auto-pops with 'accuracy:80'

      // markRecall(true) was called (80 >= 75) → advance button enabled.
      expect(
        tester
            .widget<HifzuButton>(
              find.widgetWithText(HifzuButton, 'Selesai semakan'),
            )
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets(
    'live accuracy < 75 does NOT auto-mark recall — advance button stays disabled',
    (tester) async {
      await tester.pumpWidget(_buildPage(livePopsWithResult: 'accuracy:50'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
      await tester.pumpAndSettle(); // live route auto-pops with 'accuracy:50'

      // markRecall was NOT called (50 < 75) → user must decide via manual buttons.
      expect(
        tester
            .widget<HifzuButton>(
              find.widgetWithText(HifzuButton, 'Selesai semakan'),
            )
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets(
    'live close without accuracy does not open batch Semak Bacaan sheet',
    (tester) async {
      await tester.pumpWidget(_buildPage(livePopsWithResult: 'closed'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
      await tester.pumpAndSettle(); // live pops without an accuracy result

      expect(find.text('Mula Rakam'), findsNothing);
    },
  );
}
