import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/bank_hafazan/application/bank_hafazan_providers.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/dashboard/application/dashboard_providers.dart';
import 'package:hifzu_mobile/features/hafazan/data/repositories/hafazan_repository_impl.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:hifzu_mobile/features/murajaah/application/murajaah_providers.dart';
import 'package:just_audio/just_audio.dart';

final surahsProvider = FutureProvider<List<Surah>>((ref) {
  return ref.watch(hafazanRepositoryProvider).getSurahs();
});

final surahAyahsProvider = FutureProvider.family<List<Ayah>, Surah>((
  ref,
  surah,
) {
  return ref
      .watch(hafazanRepositoryProvider)
      .getAyahs(surahId: surah.id, from: 1, to: surah.ayahCount);
});

class HafazanAttemptDraft {
  const HafazanAttemptDraft({
    required this.ayah,
    this.repetitions = 0,
    this.recalled,
  });

  final Ayah ayah;
  final int repetitions;
  final bool? recalled;

  HafazanAttemptDraft copyWith({int? repetitions, bool? recalled}) {
    return HafazanAttemptDraft(
      ayah: ayah,
      repetitions: repetitions ?? this.repetitions,
      recalled: recalled ?? this.recalled,
    );
  }
}

class HafazanFlowState {
  const HafazanFlowState({
    required this.mission,
    required this.session,
    required this.attempts,
    required this.startedAt,
    this.currentIndex = 0,
    this.hideText = false,
    this.completedSession,
  });

  final Mission mission;
  final HafazanSession session;
  final List<HafazanAttemptDraft> attempts;
  final DateTime startedAt;
  final int currentIndex;
  final bool hideText;
  final HafazanSession? completedSession;

  HafazanAttemptDraft get current => attempts[currentIndex];
  bool get isLast => currentIndex == attempts.length - 1;
  bool get canAdvance => current.recalled != null;

  HafazanFlowState copyWith({
    List<HafazanAttemptDraft>? attempts,
    int? currentIndex,
    bool? hideText,
    HafazanSession? completedSession,
  }) {
    return HafazanFlowState(
      mission: mission,
      session: session,
      attempts: attempts ?? this.attempts,
      startedAt: startedAt,
      currentIndex: currentIndex ?? this.currentIndex,
      hideText: hideText ?? this.hideText,
      completedSession: completedSession ?? this.completedSession,
    );
  }
}

class HafazanFlowController extends AsyncNotifier<HafazanFlowState> {
  @override
  Future<HafazanFlowState> build() async {
    final childId = ref.watch(selectedChildProvider);
    if (childId == null) {
      throw StateError('Select a child before starting Hafazan.');
    }

    final mission =
        ref.read(selectedMissionProvider) ??
        await ref.read(activeMissionProvider(childId).future);
    if (mission == null || mission.surahs.isEmpty) {
      throw StateError('Choose an active mission before starting Hafazan.');
    }

    final target = mission.surahs.first;
    final repository = ref.read(hafazanRepositoryProvider);
    final ayahs = await repository.getAyahs(
      surahId: target.surahId,
      from: target.startAyah,
      to: target.endAyah,
    );
    if (ayahs.isEmpty) {
      throw StateError('No ayahs were found for this mission.');
    }

    final session = await repository.startSession(
      childId: childId,
      missionId: mission.id,
      surahId: target.surahId,
      startAyah: target.startAyah,
      endAyah: target.endAyah,
    );

    return HafazanFlowState(
      mission: mission,
      session: session,
      attempts: ayahs.map((ayah) => HafazanAttemptDraft(ayah: ayah)).toList(),
      startedAt: DateTime.now(),
    );
  }

  void toggleText() {
    final value = state.requireValue;
    state = AsyncData(value.copyWith(hideText: !value.hideText));
  }

  void repeat() {
    final value = state.requireValue;
    final attempts = [...value.attempts];
    attempts[value.currentIndex] = value.current.copyWith(
      repetitions: value.current.repetitions + 1,
    );
    state = AsyncData(value.copyWith(attempts: attempts));
  }

  void markRecall(bool recalled) {
    final value = state.requireValue;
    final attempts = [...value.attempts];
    attempts[value.currentIndex] = value.current.copyWith(recalled: recalled);
    state = AsyncData(value.copyWith(attempts: attempts));
  }

  void next() {
    final value = state.requireValue;
    if (!value.canAdvance || value.isLast) return;
    state = AsyncData(
      value.copyWith(currentIndex: value.currentIndex + 1, hideText: false),
    );
  }

  Future<void> complete() async {
    final value = state.requireValue;
    if (value.attempts.any((attempt) => attempt.recalled == null)) {
      throw StateError('Complete the recall check for every ayah.');
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final completed = await ref
          .read(hafazanRepositoryProvider)
          .completeSession(
            sessionId: value.session.id,
            durationSeconds: DateTime.now()
                .difference(value.startedAt)
                .inSeconds,
            attempts: value.attempts
                .map(
                  (attempt) => {
                    'ayah_id': attempt.ayah.id,
                    'recalled': attempt.recalled,
                    'repetitions': attempt.repetitions,
                    'mistakes_count': attempt.recalled! ? 0 : 1,
                  },
                )
                .toList(),
          );
      final childId = ref.read(selectedChildProvider);
      if (childId != null) {
        ref.invalidate(murajaahDueProvider(childId));
        ref.invalidate(dashboardProvider(childId));
        ref.invalidate(missionsProvider(childId));
        ref.invalidate(activeMissionProvider(childId));
        ref.invalidate(bankEntriesProvider(childId));
      }
      return value.copyWith(completedSession: completed);
    });
  }
}

final hafazanFlowControllerProvider =
    AsyncNotifierProvider<HafazanFlowController, HafazanFlowState>(
      HafazanFlowController.new,
    );

/// Provides the [AudioPlayer] used during a Hafazan session.
/// Exposed as a separate provider so tests can override it with a fake,
/// avoiding real just_audio platform channel calls.
final hafazanAudioPlayerProvider = Provider.autoDispose<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});

/// Provides the [AudioPlayer] used for Qari recitation playback on the
/// Surah Hafalan Detail page. Separate from [hafazanAudioPlayerProvider] to
/// avoid interfering with active Hafazan session audio.
final qariAudioPlayerProvider = Provider.autoDispose<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});
