import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/mission/data/repositories/mission_repository_impl.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission_surah_option.dart';

final missionSurahOptionsProvider =
    FutureProvider.family<List<MissionSurahOption>, String>((ref, childId) {
      return ref.watch(missionRepositoryProvider).getSurahAvailability(childId);
    });

final missionsProvider = FutureProvider.family<List<Mission>, String>((
  ref,
  childId,
) {
  return ref.watch(missionRepositoryProvider).getMissions(childId);
});

final activeMissionProvider = FutureProvider.family<Mission?, String>((
  ref,
  childId,
) {
  return ref.watch(missionRepositoryProvider).getActiveMission(childId);
});

class SelectedMissionController extends Notifier<Mission?> {
  @override
  Mission? build() => null;

  void select(Mission mission) => state = mission;

  void clear() => state = null;
}

final selectedMissionProvider =
    NotifierProvider<SelectedMissionController, Mission?>(
      SelectedMissionController.new,
    );

class MissionSelectionController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<Mission?> create({
    required String childId,
    required String surahId,
    required String surahName,
    required int startAyah,
    required int endAyah,
    DateTime? dueDate,
  }) async {
    Mission? mission;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      mission = await ref
          .read(missionRepositoryProvider)
          .createMission(
            childId: childId,
            surahId: surahId,
            surahName: surahName,
            startAyah: startAyah,
            endAyah: endAyah,
            dueDate: dueDate,
          );
      ref.invalidate(missionsProvider(childId));
      ref.invalidate(activeMissionProvider(childId));
      ref.invalidate(missionSurahOptionsProvider(childId));
    });
    return mission;
  }

  Future<Mission?> start({
    required String childId,
    required String missionId,
  }) async {
    Mission? mission;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      mission = await ref
          .read(missionRepositoryProvider)
          .startMission(childId: childId, missionId: missionId);
      ref.invalidate(missionsProvider(childId));
      ref.invalidate(activeMissionProvider(childId));
    });
    return mission;
  }
}

final missionSelectionControllerProvider =
    AsyncNotifierProvider<MissionSelectionController, void>(
      MissionSelectionController.new,
    );
