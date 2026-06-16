import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/hafazan_session.dart';
import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';

class HafazanRemoteDataSource {
  HafazanRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Surah>> getSurahs() async {
    final response = await _dio.get<Map<String, dynamic>>('/surahs');
    final items = response.data!['data'] as List<dynamic>;
    return items
        .map((item) => Surah.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Ayah>> getAyahs({
    required String surahId,
    required int from,
    required int to,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/surahs/$surahId/ayahs',
      queryParameters: {'from': from, 'to': to},
    );
    final items = response.data!['data'] as List<dynamic>;
    return items
        .map((item) => Ayah.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<HafazanSession> startSession({
    required String childId,
    required String missionId,
    required String surahId,
    required int startAyah,
    required int endAyah,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/children/$childId/hafazan/sessions',
      data: {
        'mission_id': missionId,
        'surah_id': surahId,
        'start_ayah': startAyah,
        'end_ayah': endAyah,
      },
    );
    return HafazanSession.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<HafazanSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/hafazan/sessions/$sessionId/complete',
      data: {'duration_seconds': durationSeconds, 'attempts': attempts},
    );
    return HafazanSession.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }
}
