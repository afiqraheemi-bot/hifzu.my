import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

class RecitationAssessmentRemoteDataSource {
  RecitationAssessmentRemoteDataSource(this._dio);

  final Dio _dio;

  Future<RecitationAssessment> assess({
    required String targetText,
    required String transcript,
    String? ayahId,
  }) async {
    final data = <String, dynamic>{
      'target_text': targetText,
      'transcript': transcript,
    };
    if (ayahId != null) data['ayah_id'] = ayahId;

    final response = await _dio.post<Map<String, dynamic>>(
      '/ai/recitation/assess',
      data: data,
    );

    return RecitationAssessment.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }
}
