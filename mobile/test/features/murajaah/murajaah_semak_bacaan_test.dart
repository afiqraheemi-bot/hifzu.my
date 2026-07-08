import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/arabic_speech_recognizer.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/data/repositories/recitation_assessment_repository_impl.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/repositories/recitation_assessment_repository.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/live_recitation/presentation/pages/live_recitation_page.dart';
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

class _FakeRecitationAssessmentRepository
    implements RecitationAssessmentRepository {
  double accuracyScore;
  _FakeRecitationAssessmentRepository({this.accuracyScore = 80});

  @override
  Future<RecitationAssessment> assess({
    required String targetText,
    required String transcript,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
    RecitationSpeechMetadata? speechMetadata,
  }) async => RecitationAssessment(
    targetText: targetText,
    transcript: transcript,
    accuracyScore: accuracyScore,
    words: const [],
    errors: const [],
    ayahs: const [],
  );

  @override
  Future<RecitationAssessment> assessAudio({
    required String targetText,
    required RecordedRecitationAudio audio,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
  }) => assess(
    targetText: targetText,
    transcript: 'backend transcript',
    targetAyahs: targetAyahs,
    surahNumber: surahNumber,
    ayahNumber: ayahNumber,
    ayahId: ayahId,
  );
}

// ---------------------------------------------------------------------------
// Test helper
// ---------------------------------------------------------------------------

Widget _buildPage({
  _FakeMurajaahRepository? murajaahRepo,
  ArabicSpeechRecognizer? speechRecognizer,
  RecitationAssessmentRepository? assessmentRepo,
  bool liveRecitationEnabled = true, // matches production default (FeatureFlags.liveRecitation = true)
  String? livePopsWithResult, // when set, fake live route immediately pops with this result
}) {
  final repo = murajaahRepo ?? _FakeMurajaahRepository();
  final container = ProviderContainer(
    overrides: [
      murajaahRepositoryProvider.overrideWithValue(repo),
      arabicSpeechRecognizerProvider.overrideWithValue(
        speechRecognizer ?? _FakeSpeechRecognizer('قُلۡ هُوَ ٱللَّهُ أَحَدٌ'),
      ),
      recitationAudioRecorderProvider.overrideWithValue(_FakeAudioRecorder()),
      if (assessmentRepo != null)
        recitationAssessmentRepositoryProvider.overrideWithValue(
          assessmentRepo,
        ),
    ],
  );
  container.read(selectedChildProvider.notifier).select('child-1');

  if (liveRecitationEnabled) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const MurajaahSessionPage(liveRecitationEnabled: true),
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
            final extra = state.extra as Map<String, dynamic>;
            return Scaffold(
              body: Column(
                children: [
                  const Text('Live Recitation Route'),
                  Text(extra['targetText'] as String),
                  Text(extra['surahName'] as String),
                  Text('Ayah ${extra['ayahNumber']}'),
                  Text(extra['mode'] as String),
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

  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      home: MurajaahSessionPage(liveRecitationEnabled: false),
    ),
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

  testWidgets('tapping Semak Bacaan opens the recording sheet', (tester) async {
    await tester.pumpWidget(_buildPage(liveRecitationEnabled: false));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text('Mula Rakam'), findsOneWidget);
  });

  testWidgets(
    'tapping Semak Bacaan routes to Live Recitation when flag is true',
    (tester) async {
      await tester.pumpWidget(_buildPage(liveRecitationEnabled: true));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
      await tester.pumpAndSettle();

      expect(find.text('Live Recitation Route'), findsOneWidget);
      expect(find.text(_dueEntry.ayahText), findsOneWidget);
      expect(find.text('Al-Ikhlas'), findsOneWidget);
      expect(find.text('Ayah 1'), findsOneWidget);
      expect(find.text('murajaah'), findsOneWidget);
      expect(find.text('Mula Rakam'), findsNothing);
    },
  );

  testWidgets('sheet shows correct surah name and ayah number', (tester) async {
    await tester.pumpWidget(_buildPage(liveRecitationEnabled: false));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text('Al-Ikhlas'), findsWidgets);
    expect(find.text('Ayah 1'), findsWidgets);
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
    await tester.pumpWidget(_buildPage(liveRecitationEnabled: true));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Home'), findsOneWidget);
    expect(find.byType(MurajaahSessionPage), findsNothing);
  });

  testWidgets(
    'Semak Bacaan recording state shows Quran target text via QuranText widget',
    (tester) async {
      // Regression: target ayah must be rendered through QuranText (Amiri Quran,
      // letterSpacing 0.0) not a plain Text — plain Text inherits Poppins letter
      // spacing which breaks GPOS mark positioning for Uthmani combining marks.
      await tester.pumpWidget(_buildPage(liveRecitationEnabled: false));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
      await tester.pumpAndSettle();

      // Start recording — recording UI replaces the idle button.
      await tester.tap(find.text('Mula Rakam'));
      await tester.pump(); // allow setState(_isRecording = true) to propagate

      // The ayah target text must be shown via QuranText (Amiri Quran,
      // letterSpacing 0.0), not plain Text.  The session page + recording card
      // both display the same ayah via QuranText — assert at least one exists.
      expect(
        find.byWidgetPredicate(
          (w) => w is QuranText && w.text == _dueEntry.ayahText,
        ),
        findsWidgets,
      );
    },
  );

  testWidgets('AI result and recall buttons render after mocked assessment', (
    tester,
  ) async {
    final assessmentRepo = _FakeRecitationAssessmentRepository(
      accuracyScore: 80,
    );
    await tester.pumpWidget(
      _buildPage(
        liveRecitationEnabled: false,
        speechRecognizer: _FakeSpeechRecognizer('قُلۡ هُوَ ٱللَّهُ أَحَدٌ'),
        assessmentRepo: assessmentRepo,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mula Rakam'));
    await tester.pump();

    await tester.tap(find.text('Henti & Semak'));
    await tester.pumpAndSettle();

    // Score is rendered.
    expect(find.text('80%'), findsOneWidget);
    final rememberButtons = tester.widgetList<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Saya ingat'),
    );
    expect(
      rememberButtons.where((b) => b.variant == HifzuButtonVariant.primary),
      isNotEmpty,
    );
    final needsWorkButtons = tester.widgetList<HifzuButton>(
      find.widgetWithText(HifzuButton, 'Belum ingat'),
    );
    expect(needsWorkButtons, isNotEmpty);
  });

  testWidgets(
    'Semak Bacaan uses Live Recitation as primary — batch sheet is not shown',
    (tester) async {
      // liveRecitationEnabled defaults to true; verify Live Recitation is primary.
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
      await tester.pumpWidget(
        _buildPage(livePopsWithResult: 'accuracy:80'),
      );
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
      await tester.pumpWidget(
        _buildPage(livePopsWithResult: 'accuracy:50'),
      );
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
    'live fallback result opens batch Semak Bacaan sheet',
    (tester) async {
      await tester.pumpWidget(
        _buildPage(livePopsWithResult: LiveRecitationPage.batchFallbackResult),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(HifzuButton, 'Semak Bacaan'));
      await tester.pumpAndSettle(); // live pops with 'batch_fallback'

      // _openBatchSemakBacaan should have been called — sheet shows recording UI.
      expect(find.text('Mula Rakam'), findsOneWidget);
    },
  );
}
