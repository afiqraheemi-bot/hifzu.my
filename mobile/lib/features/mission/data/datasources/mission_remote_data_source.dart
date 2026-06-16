import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission_surah_option.dart';

class MissionRemoteDataSource {
  MissionRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Mission>> getMissions(String childId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/children/$childId/missions',
    );
    final items = response.data!['data'] as List<dynamic>;
    return items
        .map((item) => Mission.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Mission?> getActiveMission(String childId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/children/$childId/missions/active',
      );
      return Mission.fromJson(response.data!['data'] as Map<String, dynamic>);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<List<MissionSurahOption>> getSurahAvailability(String childId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/children/$childId/missions/surah-availability',
    );
    final items = response.data!['data'] as List<dynamic>;
    return items
        .map(
          (item) => MissionSurahOption.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<Mission> createMission({
    required String childId,
    required String surahId,
    required String surahName,
    required int startAyah,
    required int endAyah,
    DateTime? dueDate,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/children/$childId/missions',
      data: {
        'title': 'Misi $surahName Ayah $startAyah-$endAyah',
        'mission_type': 'memorization',
        'target_sessions': endAyah - startAyah + 1,
        'target_ayahs': endAyah - startAyah + 1,
        if (dueDate != null) 'due_date': _dateOnly(dueDate),
        'surahs': [
          {
            'surah_id': surahId,
            'start_ayah': startAyah,
            'end_ayah': endAyah,
            'sequence_order': 1,
          },
        ],
      },
    );
    return Mission.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<Mission> startMission({
    required String childId,
    required String missionId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/children/$childId/missions/$missionId/start',
    );
    return Mission.fromJson(response.data!['data'] as Map<String, dynamic>);
  }
}
