import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/mission/data/datasources/mission_remote_data_source.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission_surah_option.dart';
import 'package:hifzu_mobile/features/mission/domain/repositories/mission_repository.dart';

class MissionRepositoryImpl implements MissionRepository {
  MissionRepositoryImpl(this._remote);
  final MissionRemoteDataSource _remote;

  @override
  Future<List<Mission>> getMissions(String childId) =>
      _remote.getMissions(childId);

  @override
  Future<Mission?> getActiveMission(String childId) =>
      _remote.getActiveMission(childId);

  @override
  Future<List<MissionSurahOption>> getSurahAvailability(String childId) =>
      _remote.getSurahAvailability(childId);

  @override
  Future<Mission> createMission({
    required String childId,
    required String surahId,
    required String surahName,
    required int startAyah,
    required int endAyah,
    DateTime? dueDate,
  }) => _remote.createMission(
    childId: childId,
    surahId: surahId,
    surahName: surahName,
    startAyah: startAyah,
    endAyah: endAyah,
    dueDate: dueDate,
  );

  @override
  Future<Mission> startMission({
    required String childId,
    required String missionId,
  }) => _remote.startMission(childId: childId, missionId: missionId);
}

final missionRepositoryProvider = Provider<MissionRepository>((ref) {
  return MissionRepositoryImpl(MissionRemoteDataSource(ref.watch(dioProvider)));
});
