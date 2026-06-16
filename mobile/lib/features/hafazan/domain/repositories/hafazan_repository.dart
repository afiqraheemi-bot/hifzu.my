import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';

abstract interface class HafazanRepository {
  Future<List<Surah>> getSurahs();
  Future<List<Ayah>> getAyahs({
    required String surahId,
    required int from,
    required int to,
  });
  Future<HafazanSession> startSession({
    required String childId,
    required String missionId,
    required String surahId,
    required int startAyah,
    required int endAyah,
  });
  Future<HafazanSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  });
}
