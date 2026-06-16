import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/murajaah_due_entry.dart';
import 'package:hifzu_mobile/features/murajaah/domain/entities/revision_session.dart';

class MurajaahRemoteDataSource {
  MurajaahRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<MurajaahDueEntry>> getDue(String childId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/children/$childId/murajaah/due',
    );
    final items = response.data!['data'] as List<dynamic>;
    return items
        .map((item) => MurajaahDueEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<RevisionSession>> getSessions(String childId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/children/$childId/murajaah/sessions',
    );
    final items = response.data!['data'] as List<dynamic>;
    return items
        .map((item) => RevisionSession.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<RevisionSession> createSession({
    required String childId,
    required String surahId,
    required int startAyah,
    required int endAyah,
    String murajaahType = 'scheduled',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/children/$childId/murajaah/sessions',
      data: {
        'surah_id': surahId,
        'start_ayah': startAyah,
        'end_ayah': endAyah,
        'murajaah_type': murajaahType,
      },
    );
    return RevisionSession.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<RevisionSession> completeSession({
    required String sessionId,
    required int durationSeconds,
    required List<Map<String, dynamic>> attempts,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/murajaah/sessions/$sessionId/complete',
      data: {'duration_seconds': durationSeconds, 'attempts': attempts},
    );
    return RevisionSession.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }
}
