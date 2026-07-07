import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/presentation/components/components.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/arabic_speech_recognizer.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_haptics.dart';
import 'package:hifzu_mobile/features/ai_recitation/data/repositories/recitation_assessment_repository_impl.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/repositories/recitation_assessment_repository.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/presentation/pages/hafazan_page.dart';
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

class _FakeSpeechRecognizer implements ArabicSpeechRecognizer {
  _FakeSpeechRecognizer(this.transcript, {this.lastMetadata});

  final String transcript;
  @override
  final RecitationSpeechMetadata? lastMetadata;
  int listenCount = 0;
  int stopCount = 0;

  @override
  Future<void> cancel() async {}

  @override
  Future<String> listen() async {
    listenCount++;
    return transcript;
  }

  @override
  Future<void> stop() async => stopCount++;
}

class _FakeRecitationAssessmentRepository
    implements RecitationAssessmentRepository {
  _FakeRecitationAssessmentRepository({this.assessment});

  final RecitationAssessment? assessment;
  String? lastTargetText;
  String? lastTranscript;
  int? lastSurahNumber;
  int? lastAyahNumber;
  RecitationSpeechMetadata? lastSpeechMetadata;
  List<RecitationTargetAyah> lastTargetAyahs = const [];

  @override
  Future<RecitationAssessment> assess({
    required String targetText,
    required String transcript,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
    RecitationSpeechMetadata? speechMetadata,
  }) async {
    lastTargetText = targetText;
    lastTranscript = transcript;
    lastSurahNumber = surahNumber;
    lastAyahNumber = ayahNumber;
    lastSpeechMetadata = speechMetadata;
    lastTargetAyahs = targetAyahs;
    return assessment ??
        RecitationAssessment(
          targetText: targetText,
          transcript: transcript,
          accuracyScore: 100,
          words: [
            RecitationWordAssessment(
              index: 0,
              ayah: ayahNumber,
              target: targetText,
              spoken: transcript,
              isCorrect: true,
            ),
          ],
          errors: const [],
          ayahs: [
            RecitationAyahAssessment(
              ayah: ayahNumber ?? 1,
              targetText: targetText,
              spokenText: transcript,
              status: 'correct',
              confidence: 1,
              words: [
                RecitationWordAssessment(
                  index: 0,
                  ayah: ayahNumber,
                  target: targetText,
                  spoken: transcript,
                  isCorrect: true,
                ),
              ],
              errors: const [],
            ),
          ],
        );
  }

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

class _FakeRecitationHaptics implements RecitationHaptics {
  int assessmentCount = 0;
  RecitationAssessment? lastAssessment;

  @override
  Future<void> notifyAssessment(RecitationAssessment assessment) async {
    assessmentCount++;
    lastAssessment = assessment;
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Widget _buildPage(
  _FakeAudioPlayer fakePlayer,
  HafazanFlowState initialState, {
  ArabicSpeechRecognizer? speechRecognizer,
  RecitationAssessmentRepository? assessmentRepository,
  RecitationHaptics? haptics,
  bool liveRecitationEnabled = false,
}) {
  final overrides = [
    hafazanFlowControllerProvider.overrideWith(
      () => _FakeFlowController(initialState),
    ),
    hafazanAudioPlayerProvider.overrideWithValue(fakePlayer),
    if (speechRecognizer != null)
      arabicSpeechRecognizerProvider.overrideWithValue(speechRecognizer),
    if (assessmentRepository != null)
      recitationAssessmentRepositoryProvider.overrideWithValue(
        assessmentRepository,
      ),
    if (haptics != null) recitationHapticsProvider.overrideWithValue(haptics),
  ];

  if (liveRecitationEnabled) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const HafazanPage(liveRecitationEnabled: true),
        ),
        GoRoute(
          path: AppRoutes.liveRecitation,
          builder: (_, state) {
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
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(home: HafazanPage(liveRecitationEnabled: liveRecitationEnabled)),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  Future<void> openAndSubmitAssessment(WidgetTester tester) async {
    await tester.tap(find.text('Semak Bacaan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mula Rakam'));
    await tester.pump();
    await tester.tap(find.text('Henti & Semak'));
    await tester.pumpAndSettle();
  }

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
      expect(semakButton.variant, HifzuButtonVariant.outline);

      // Secondary actions use ghost HIFZU buttons (reduced visual weight).
      final ulangButton = tester.widget<HifzuButton>(
        find.widgetWithText(HifzuButton, 'Ulang · 0'),
      );
      expect(ulangButton.variant, HifzuButtonVariant.ghost);

      // Semak Bacaan appears below Dengar.
      final dengarTop = tester
          .getTopLeft(find.widgetWithText(HifzuButton, 'Dengar'))
          .dy;
      final semakTop = tester
          .getTopLeft(find.widgetWithText(HifzuButton, 'Semak Bacaan'))
          .dy;
      expect(semakTop, greaterThan(dengarTop));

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

  testWidgets('Semak Bacaan targets the current ayah only', (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    final recognizer = _FakeSpeechRecognizer(_ayah1.text);
    final assessmentRepository = _FakeRecitationAssessmentRepository();
    await tester.pumpWidget(
      _buildPage(
        fakePlayer,
        _twoAyahState,
        speechRecognizer: recognizer,
        assessmentRepository: assessmentRepository,
      ),
    );
    await tester.pumpAndSettle();

    await openAndSubmitAssessment(tester);

    expect(assessmentRepository.lastTargetText, _ayah1.text);
    expect(assessmentRepository.lastAyahNumber, isNull);
    expect(assessmentRepository.lastTargetAyahs, hasLength(1));
    expect(assessmentRepository.lastTargetAyahs.single.ayah, 1);
    expect(assessmentRepository.lastTargetAyahs.single.text, _ayah1.text);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Ketepatan hafazan · Mantap'), findsOneWidget);
  });

  testWidgets('Semak Bacaan routes to Live Recitation when flag is true', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(
      _buildPage(fakePlayer, _twoAyahState, liveRecitationEnabled: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text('Live Recitation Route'), findsOneWidget);
    expect(find.text(_ayah1.text), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsOneWidget);
    expect(find.text('Ayah 1'), findsOneWidget);
    expect(find.text('hafazan'), findsOneWidget);
    expect(find.text('Mula Rakam'), findsNothing);
  });

  testWidgets('Semak Bacaan forwards STT confidence metadata', (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    const metadata = RecitationSpeechMetadata(
      transcriptConfidence: 0.91,
      alternatives: [
        RecitationTranscriptAlternative(
          transcript: 'بسم الله',
          confidence: 0.91,
        ),
      ],
      duration: Duration(milliseconds: 1400),
    );
    final recognizer = _FakeSpeechRecognizer(
      _ayah1.text,
      lastMetadata: metadata,
    );
    final assessmentRepository = _FakeRecitationAssessmentRepository();
    await tester.pumpWidget(
      _buildPage(
        fakePlayer,
        _twoAyahState,
        speechRecognizer: recognizer,
        assessmentRepository: assessmentRepository,
      ),
    );
    await tester.pumpAndSettle();

    await openAndSubmitAssessment(tester);

    expect(assessmentRepository.lastSpeechMetadata?.transcriptConfidence, 0.91);
    expect(
      assessmentRepository.lastSpeechMetadata?.alternatives.single.transcript,
      'بسم الله',
    );
    expect(assessmentRepository.lastSpeechMetadata?.hasTimestamps, isFalse);
  });

  testWidgets('Semak Bacaan notifies haptics for critical mistakes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    final recognizer = _FakeSpeechRecognizer('بِسۡمِ');
    final haptics = _FakeRecitationHaptics();
    final assessmentRepository = _FakeRecitationAssessmentRepository(
      assessment: const RecitationAssessment(
        targetText: 'بِسۡمِ ٱللَّهِ',
        transcript: 'بِسۡمِ',
        accuracyScore: 50,
        words: [
          RecitationWordAssessment(
            index: 1,
            target: 'ٱللَّهِ',
            isCorrect: false,
            errorType: 'missing_word',
            severity: 'critical',
          ),
        ],
        errors: [
          RecitationErrorLocation(
            index: 1,
            target: 'ٱللَّهِ',
            errorType: 'missing_word',
            severity: 'critical',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      _buildPage(
        fakePlayer,
        _twoAyahState,
        speechRecognizer: recognizer,
        assessmentRepository: assessmentRepository,
        haptics: haptics,
      ),
    );
    await tester.pumpAndSettle();

    await openAndSubmitAssessment(tester);

    expect(haptics.assessmentCount, 1);
    expect(haptics.lastAssessment?.errors.single.errorType, 'missing_word');
  });

  testWidgets('Moving to next ayah changes Semak Bacaan target', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    final recognizer = _FakeSpeechRecognizer(_ayah2.text);
    final assessmentRepository = _FakeRecitationAssessmentRepository();
    await tester.pumpWidget(
      _buildPage(
        fakePlayer,
        _twoAyahState,
        speechRecognizer: recognizer,
        assessmentRepository: assessmentRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saya ingat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ayat seterusnya'));
    await tester.pumpAndSettle();
    await openAndSubmitAssessment(tester);

    expect(assessmentRepository.lastTargetText, _ayah2.text);
    expect(assessmentRepository.lastAyahNumber, isNull);
    expect(assessmentRepository.lastTargetAyahs.single.ayah, 2);
    expect(assessmentRepository.lastTargetAyahs.single.text, _ayah2.text);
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
    await tester.pumpWidget(
      _buildPage(fakePlayer, _twoAyahState, liveRecitationEnabled: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Home'), findsOneWidget);
    expect(find.byType(HafazanPage), findsNothing);
  });
}
