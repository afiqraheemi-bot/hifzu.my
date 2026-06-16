import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission_surah_option.dart';

abstract interface class MissionRepository {
  Future<List<Mission>> getMissions(String childId);
  Future<Mission?> getActiveMission(String childId);
  Future<List<MissionSurahOption>> getSurahAvailability(String childId);
  Future<Mission> createMission({
    required String childId,
    required String surahId,
    required String surahName,
    required int startAyah,
    required int endAyah,
    DateTime? dueDate,
  });
  Future<Mission> startMission({
    required String childId,
    required String missionId,
  });
}
