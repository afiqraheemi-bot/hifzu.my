import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/dashboard/application/dashboard_providers.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/murajaah/data/repositories/murajaah_repository_impl.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/murajaah_due_entry.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/revision_session.dart';

final murajaahDueProvider =
    FutureProvider.family<List<MurajaahDueEntry>, String>(
      (ref, childId) => ref.watch(murajaahRepositoryProvider).getDue(childId),
    );

final murajaahSessionsProvider =
    FutureProvider.family<List<RevisionSession>, String>(
      (ref, childId) =>
          ref.watch(murajaahRepositoryProvider).getSessions(childId),
    );

class MurajaahAttemptDraft {
  const MurajaahAttemptDraft({
    required this.entry,
    this.repetitions = 0,
    this.recalled,
  });

  final MurajaahDueEntry entry;
  final int repetitions;
  final bool? recalled;

  MurajaahAttemptDraft copyWith({int? repetitions, bool? recalled}) {
    return MurajaahAttemptDraft(
      entry: entry,
      repetitions: repetitions ?? this.repetitions,
      recalled: recalled ?? this.recalled,
    );
  }
}

class MurajaahFlowState {
  const MurajaahFlowState({
    required this.attempts,
    required this.sessionsBySurah,
    required this.startedAt,
    this.currentIndex = 0,
    this.hideText = false,
    this.completedSessions,
  });

  final List<MurajaahAttemptDraft> attempts;

  /// Created/in-progress Murajaah sessions, keyed by surah id.
  final Map<String, RevisionSession> sessionsBySurah;
  final DateTime startedAt;
  final int currentIndex;
  final bool hideText;
  final List<RevisionSession>? completedSessions;

  MurajaahAttemptDraft get current => attempts[currentIndex];
  bool get isLast => currentIndex == attempts.length - 1;
  bool get canAdvance => current.recalled != null;

  int get totalXpEarned =>
      completedSessions?.fold<int>(0, (sum, s) => sum + s.xpEarned) ?? 0;

  int get totalRepetitions =>
      attempts.fold<int>(0, (sum, a) => sum + a.repetitions);

  double get averageAccuracy {
    final sessions = completedSessions;
    if (sessions == null || sessions.isEmpty) return 0;
    final scores = sessions.map((s) => s.accuracyScore ?? 0);
    return scores.reduce((a, b) => a + b) / sessions.length;
  }

  MurajaahFlowState copyWith({
    List<MurajaahAttemptDraft>? attempts,
    int? currentIndex,
    bool? hideText,
    List<RevisionSession>? completedSessions,
  }) {
    return MurajaahFlowState(
      attempts: attempts ?? this.attempts,
      sessionsBySurah: sessionsBySurah,
      startedAt: startedAt,
      currentIndex: currentIndex ?? this.currentIndex,
      hideText: hideText ?? this.hideText,
      completedSessions: completedSessions ?? this.completedSessions,
    );
  }
}

/// Groups due entries by surah, preserving the order they first appear in.
List<(String surahId, List<MurajaahDueEntry> entries)> _groupBySurah(
  List<MurajaahDueEntry> entries,
) {
  final groups = <String, List<MurajaahDueEntry>>{};
  for (final entry in entries) {
    groups.putIfAbsent(entry.surahId, () => []).add(entry);
  }
  return groups.entries.map((e) => (e.key, e.value)).toList();
}

class MurajaahFlowController extends AsyncNotifier<MurajaahFlowState> {
  @override
  Future<MurajaahFlowState> build() async {
    final childId = ref.watch(selectedChildProvider);
    if (childId == null) {
      throw StateError('Select a child before starting Murajaah.');
    }

    // Read (not watch) the due queue: this provider is invalidated by
    // `complete()` once the session finishes, and watching it here would
    // cause this controller to rebuild and discard the completed result.
    final due = await ref.read(murajaahDueProvider(childId).future);
    if (due.isEmpty) {
      throw StateError('No ayahs are due for revision today.');
    }

    final repository = ref.read(murajaahRepositoryProvider);
    final sessionsBySurah = <String, RevisionSession>{};
    for (final (surahId, entries) in _groupBySurah(due)) {
      final ayahNumbers = entries.map((e) => e.ayahNumber);
      final session = await repository.createSession(
        childId: childId,
        surahId: surahId,
        startAyah: ayahNumbers.reduce((a, b) => a < b ? a : b),
        endAyah: ayahNumbers.reduce((a, b) => a > b ? a : b),
      );
      sessionsBySurah[surahId] = session;
    }

    return MurajaahFlowState(
      attempts: due.map((entry) => MurajaahAttemptDraft(entry: entry)).toList(),
      sessionsBySurah: sessionsBySurah,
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
      final repository = ref.read(murajaahRepositoryProvider);
      final durationSeconds = DateTime.now()
          .difference(value.startedAt)
          .inSeconds;

      final completed = <RevisionSession>[];
      for (final (surahId, _) in _groupBySurah(
        value.attempts.map((a) => a.entry).toList(),
      )) {
        final session = value.sessionsBySurah[surahId]!;
        final attempts = value.attempts
            .where((a) => a.entry.surahId == surahId)
            .map(
              (a) => {
                'ayah_id': a.entry.ayahId,
                'recalled': a.recalled,
                'repetitions': a.repetitions,
                'mistakes_count': a.recalled! ? 0 : 1,
              },
            )
            .toList();
        completed.add(
          await repository.completeSession(
            sessionId: session.id,
            durationSeconds: durationSeconds,
            attempts: attempts,
          ),
        );
      }

      final childId = ref.read(selectedChildProvider);
      if (childId != null) {
        ref.invalidate(murajaahDueProvider(childId));
        ref.invalidate(dashboardProvider(childId));
        ref.invalidate(missionsProvider(childId));
        ref.invalidate(activeMissionProvider(childId));
      }
      return value.copyWith(completedSessions: completed);
    });
  }
}

final murajaahFlowControllerProvider =
    AsyncNotifierProvider<MurajaahFlowController, MurajaahFlowState>(
      MurajaahFlowController.new,
    );
