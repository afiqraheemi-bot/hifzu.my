import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/arabic_speech_recognizer.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/data/repositories/recitation_assessment_repository_impl.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/repositories/recitation_assessment_repository.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/surah_hafalan_group.dart';
import 'package:hifzu_mobile/features/hafazan/application/hafazan_providers.dart';
import 'package:hifzu_mobile/features/hafazan/data/repositories/hafazan_repository_impl.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/hafazan/domain/repositories/hafazan_repository.dart';
import 'package:hifzu_mobile/features/murajaah/presentation/pages/surah_hafalan_detail_page.dart';
import 'package:just_audio/just_audio.dart';

// ---------------------------------------------------------------------------
// Fake audio player — records calls without hitting the platform channel.
// ---------------------------------------------------------------------------

class _FakeAudioPlayer implements AudioPlayer {
  final List<String> urlsSet = [];
  int stopCallCount = 0;

  @override
  Future<void> stop() async => stopCallCount++;

  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    dynamic tag,
    Duration? initialPosition,
    bool preload = true,
  }) async {
    urlsSet.add(url);
    return null;
  }

  @override
  Future<void> play() async {}

  @override
  Stream<PlayerState> get playerStateStream =>
      Stream.value(PlayerState(false, ProcessingState.completed));

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    '${invocation.memberName} not implemented in _FakeAudioPlayer',
  );
}

// ---------------------------------------------------------------------------
// Fake Hafazan repository — returns preset ayahs without hitting the network.
// ---------------------------------------------------------------------------

class _FakeHafazanRepository implements HafazanRepository {
  const _FakeHafazanRepository({required this.ayahs});

  final List<Ayah> ayahs;

  @override
  Future<List<Ayah>> getAyahs({
    required String surahId,
    required int from,
    required int to,
  }) async => ayahs.where((a) => a.number >= from && a.number <= to).toList();

  @override
  Future<List<Surah>> getSurahs() async => const [];

  @override
  Future<HafazanSession> startSession({
    required String childId,
    required String missionId,
    required String surahId,
    required int startAyah,
    required int endAyah,
  }) => throw UnimplementedError();

  @override
  Future<HafazanSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) => throw UnimplementedError();
}

class _FakeSpeechRecognizer implements ArabicSpeechRecognizer {
  _FakeSpeechRecognizer(List<String> transcripts)
    : _transcripts = List.of(transcripts);

  final List<String> _transcripts;
  @override
  RecitationSpeechMetadata? get lastMetadata => null;
  int listenCount = 0;
  int stopCount = 0;
  int cancelCount = 0;

  @override
  Future<void> cancel() async => cancelCount++;

  @override
  Future<String> listen() async {
    final index = listenCount;
    listenCount++;
    if (_transcripts.isEmpty) return '';
    if (index >= _transcripts.length) return _transcripts.last;
    return _transcripts[index];
  }

  @override
  Future<void> stop() async => stopCount++;
}

class _FakeRecitationAssessmentRepository
    implements RecitationAssessmentRepository {
  String? lastTargetText;
  String? lastTranscript;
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
    lastSpeechMetadata = speechMetadata;
    lastTargetAyahs = targetAyahs;
    return const RecitationAssessment(
      targetText: 'قل هو الله أحد',
      transcript: 'قل هو الرحمن أحد',
      accuracyScore: 75,
      words: [
        RecitationWordAssessment(
          index: 0,
          target: 'قل',
          spoken: 'قل',
          isCorrect: true,
        ),
        RecitationWordAssessment(
          index: 1,
          target: 'هو',
          spoken: 'هو',
          isCorrect: true,
        ),
        RecitationWordAssessment(
          index: 2,
          target: 'الله',
          spoken: 'الرحمن',
          isCorrect: false,
        ),
        RecitationWordAssessment(
          index: 3,
          target: 'أحد',
          spoken: 'أحد',
          isCorrect: true,
        ),
      ],
      errors: [
        RecitationErrorLocation(
          index: 2,
          ayah: 1,
          target: 'الله',
          spoken: 'الرحمن',
          errorType: 'incorrect_word',
          severity: 'critical',
          confidence: 0.9,
        ),
      ],
      ayahs: [
        RecitationAyahAssessment(
          ayah: 1,
          targetText: 'قل هو الله أحد',
          spokenText: 'قل هو الرحمن أحد',
          status: 'incorrect',
          confidence: 0.75,
          words: [
            RecitationWordAssessment(
              index: 0,
              ayah: 1,
              target: 'قل',
              spoken: 'قل',
              isCorrect: true,
            ),
            RecitationWordAssessment(
              index: 1,
              ayah: 1,
              target: 'هو',
              spoken: 'هو',
              isCorrect: true,
            ),
            RecitationWordAssessment(
              index: 2,
              ayah: 1,
              target: 'الله',
              spoken: 'الرحمن',
              isCorrect: false,
              errorType: 'incorrect_word',
              severity: 'critical',
            ),
            RecitationWordAssessment(
              index: 3,
              ayah: 1,
              target: 'أحد',
              spoken: 'أحد',
              isCorrect: true,
            ),
          ],
          errors: [
            RecitationErrorLocation(
              index: 2,
              ayah: 1,
              target: 'الله',
              spoken: 'الرحمن',
              errorType: 'incorrect_word',
              severity: 'critical',
              confidence: 0.9,
            ),
          ],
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

// ---------------------------------------------------------------------------
// Test fixtures
// ---------------------------------------------------------------------------

const _surahId = 'surah-112';

const _entry1 = BankEntry(
  id: 'b1',
  status: 'memorized',
  ayahId: 'ayah-1',
  surahId: _surahId,
  surahNumber: 112,
  surahAyahCount: 4,
  ayahNumber: 1,
  ayahText: 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ',
  surahName: 'Al-Ikhlas',
  surahNameArabic: 'الإخلاص',
  nextRevisionAt: null,
);

const _entry2 = BankEntry(
  id: 'b2',
  status: 'memorized',
  ayahId: 'ayah-2',
  surahId: _surahId,
  surahNumber: 112,
  surahAyahCount: 4,
  ayahNumber: 2,
  ayahText: 'ٱللَّهُ ٱلصَّمَدُ',
  surahName: 'Al-Ikhlas',
  surahNameArabic: 'الإخلاص',
  nextRevisionAt: null,
);

const _entry3 = BankEntry(
  id: 'b3',
  status: 'memorized',
  ayahId: 'ayah-3',
  surahId: _surahId,
  surahNumber: 112,
  surahAyahCount: 4,
  ayahNumber: 3,
  ayahText: 'لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ',
  surahName: 'Al-Ikhlas',
  surahNameArabic: 'الإخلاص',
  nextRevisionAt: null,
);

const _ayah1 = Ayah(
  id: 'ayah-1',
  number: 1,
  text: 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ',
  audioUrl: 'url-1',
);
const _ayah2 = Ayah(
  id: 'ayah-2',
  number: 2,
  text: 'ٱللَّهُ ٱلصَّمَدُ',
  audioUrl: 'url-2',
);
const _ayah3 = Ayah(
  id: 'ayah-3',
  number: 3,
  text: 'لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ',
  audioUrl: 'url-3',
);

const _fullGroup = SurahHafalanGroup(
  number: 112,
  name: 'Al-Ikhlas',
  entries: [_entry1, _entry2, _entry3],
);

// Group where ayah 2 is NOT memorised — only entries for ayah 1 and 3.
const _partialGroup = SurahHafalanGroup(
  number: 112,
  name: 'Al-Ikhlas',
  entries: [_entry1, _entry3],
);

// ---------------------------------------------------------------------------
// Helper
// ---------------------------------------------------------------------------

Widget _buildPage({
  required _FakeAudioPlayer player,
  required _FakeHafazanRepository repo,
  required SurahHafalanGroup group,
  ArabicSpeechRecognizer? speechRecognizer,
  RecitationAssessmentRepository? assessmentRepository,
}) {
  return ProviderScope(
    overrides: [
      qariAudioPlayerProvider.overrideWithValue(player),
      hafazanRepositoryProvider.overrideWithValue(repo),
      if (speechRecognizer != null)
        arabicSpeechRecognizerProvider.overrideWithValue(speechRecognizer),
      if (assessmentRepository != null)
        recitationAssessmentRepositoryProvider.overrideWithValue(
          assessmentRepository,
        ),
    ],
    child: MaterialApp(
      home: SurahHafalanDetailPage(surahId: _surahId, initialGroup: group),
    ),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  testWidgets('Dengar Bacaan Qari button is visible', (tester) async {
    await tester.pumpWidget(
      _buildPage(
        player: _FakeAudioPlayer(),
        repo: const _FakeHafazanRepository(ayahs: [_ayah1]),
        group: const SurahHafalanGroup(
          number: 112,
          name: 'Al-Ikhlas',
          entries: [_entry1],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dengar Bacaan Qari'), findsOneWidget);
    expect(find.byType(QuranText), findsOneWidget);
  });

  testWidgets('tapping Dengar Bacaan Qari plays memorised ayahs in order', (
    tester,
  ) async {
    // Tall viewport so the button isn't pushed off screen by 3 ayah cards.
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(
      _buildPage(
        player: fakePlayer,
        repo: const _FakeHafazanRepository(ayahs: [_ayah1, _ayah2, _ayah3]),
        group: _fullGroup,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dengar Bacaan Qari'));
    await tester.pumpAndSettle();

    expect(fakePlayer.urlsSet, ['url-1', 'url-2', 'url-3']);
  });

  testWidgets(
    'only memorised ayahs are played — non-memorised range is excluded',
    (tester) async {
      final fakePlayer = _FakeAudioPlayer();
      // Repo returns all 3 ayahs in range, but the group only has entries for 1 and 3.
      await tester.pumpWidget(
        _buildPage(
          player: fakePlayer,
          repo: const _FakeHafazanRepository(ayahs: [_ayah1, _ayah2, _ayah3]),
          group: _partialGroup,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dengar Bacaan Qari'));
      await tester.pumpAndSettle();

      expect(
        fakePlayer.urlsSet,
        ['url-1', 'url-3'],
        reason: 'ayah 2 is not in the memorised set and must be skipped',
      );
    },
  );

  testWidgets('leaving the page stops playback', (tester) async {
    final fakePlayer = _FakeAudioPlayer();
    await tester.pumpWidget(
      _buildPage(
        player: fakePlayer,
        repo: const _FakeHafazanRepository(ayahs: [_ayah1]),
        group: const SurahHafalanGroup(
          number: 112,
          name: 'Al-Ikhlas',
          entries: [_entry1],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final stopCountBefore = fakePlayer.stopCallCount;

    // Replace widget tree to trigger dispose() on _DetailBodyState.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();

    expect(
      fakePlayer.stopCallCount,
      greaterThan(stopCountBefore),
      reason: 'dispose() must call stop() when the page is left',
    );
  });

  testWidgets('Semak Bacaan opens recording check screen without early error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildPage(
        player: _FakeAudioPlayer(),
        repo: const _FakeHafazanRepository(ayahs: [_ayah1]),
        speechRecognizer: _FakeSpeechRecognizer(['']),
        group: const SurahHafalanGroup(
          number: 112,
          name: 'Al-Ikhlas',
          entries: [_entry1],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Semak Bacaan'));
    await tester.pumpAndSettle();

    expect(find.text('Mula Rakam'), findsOneWidget);
    expect(find.text('Al-Ikhlas'), findsWidgets);
    expect(find.text('Ayah 1'), findsWidgets);
    expect(find.text('Tiada bacaan dikesan. Sila cuba semula.'), findsNothing);
  });

  testWidgets('Semak Bacaan shows no-recitation message only after recording', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final recognizer = _FakeSpeechRecognizer(['']);

    await tester.pumpWidget(
      _buildPage(
        player: _FakeAudioPlayer(),
        repo: const _FakeHafazanRepository(ayahs: [_ayah1]),
        speechRecognizer: recognizer,
        group: const SurahHafalanGroup(
          number: 112,
          name: 'Al-Ikhlas',
          entries: [_entry1],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Semak Bacaan'));
    await tester.pumpAndSettle();
    expect(find.text('Tiada bacaan dikesan. Sila cuba semula.'), findsNothing);

    await tester.tap(find.text('Mula Rakam'));
    await tester.pump();

    expect(find.text('Sedang merakam...'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('Henti & Semak'), findsOneWidget);
    expect(find.text('Tiada bacaan dikesan. Sila cuba semula.'), findsNothing);

    await tester.tap(find.text('Henti & Semak'));
    await tester.pumpAndSettle();

    expect(recognizer.listenCount, 1);
    expect(recognizer.stopCount, 1);
    expect(
      find.text('Tiada bacaan dikesan. Sila cuba semula.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Semak Bacaan retry clears empty-audio message and checks again',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final recognizer = _FakeSpeechRecognizer(['', 'قل هو الرحمن أحد']);
      final assessmentRepository = _FakeRecitationAssessmentRepository();

      await tester.pumpWidget(
        _buildPage(
          player: _FakeAudioPlayer(),
          repo: const _FakeHafazanRepository(ayahs: [_ayah1]),
          speechRecognizer: recognizer,
          assessmentRepository: assessmentRepository,
          group: const SurahHafalanGroup(
            number: 112,
            name: 'Al-Ikhlas',
            entries: [_entry1],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Semak Bacaan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mula Rakam'));
      await tester.pump();
      await tester.tap(find.text('Henti & Semak'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tiada bacaan dikesan. Sila cuba semula.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Mula Rakam'));
      await tester.pump();
      expect(find.text('Sedang merakam...'), findsOneWidget);
      expect(
        find.text('Tiada bacaan dikesan. Sila cuba semula.'),
        findsNothing,
      );

      await tester.tap(find.text('Henti & Semak'));
      await tester.pumpAndSettle();

      expect(recognizer.listenCount, 2);
      expect(recognizer.stopCount, 2);
      expect(assessmentRepository.lastTranscript, 'قل هو الرحمن أحد');
      expect(assessmentRepository.lastTargetText, 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ');
      expect(assessmentRepository.lastTargetAyahs.single.ayah, 1);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('Ayah 1'), findsWidgets);
      expect(find.text('Lafaz tidak sepadan'), findsOneWidget);
      expect(find.text('Butiran ayah'), findsOneWidget);
    },
  );
}
