import 'package:dio/dio.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

class RecitationAssessmentRemoteDataSource {
  RecitationAssessmentRemoteDataSource(this._dio);

  final Dio _dio;

  Future<RecitationAssessment> assess({
    required String targetText,
    required String transcript,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
    RecitationSpeechMetadata? speechMetadata,
  }) async {
    final data = <String, dynamic>{
      'target_text': targetText,
      'transcript': transcript,
    };
    if (speechMetadata != null) {
      data.addAll(speechMetadata.toJson());
    }
    if (surahNumber != null) data['surah_number'] = surahNumber;
    if (ayahNumber != null) data['ayah_number'] = ayahNumber;
    if (targetAyahs.isNotEmpty) {
      data['target_ayahs'] = targetAyahs.map((ayah) => ayah.toJson()).toList();
    }
    if (ayahId != null) data['ayah_id'] = ayahId;

    final response = await _dio.post<Map<String, dynamic>>(
      '/ai/recitation/assess',
      data: data,
    );

    return RecitationAssessment.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<RecitationAssessment> assessAudio({
    required String targetText,
    required RecordedRecitationAudio audio,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
  }) async {
    final data = <String, dynamic>{
      'target_text': targetText,
      'audio': MultipartFile.fromBytes(
        audio.bytes,
        filename: audio.filename,
        contentType: DioMediaType.parse(audio.contentType),
      ),
    };
    // Send the AudioContext sample rate that was used when capturing and building
    // the WAV header. The server compares this against the WAV header field to
    // detect any sample-rate mismatch before forwarding to Deepgram.
    if (audio.sampleRate != null) {
      data['audio_context_sample_rate'] = audio.sampleRate;
    }
    if (audio.duration != null) {
      data['flutter_recording_duration_ms'] = audio.duration!.inMilliseconds;
    }
    if (surahNumber != null) data['surah_number'] = surahNumber;
    if (ayahNumber != null) data['ayah_number'] = ayahNumber;
    if (targetAyahs.isNotEmpty) {
      data['target_ayahs'] = targetAyahs.map((ayah) => ayah.toJson()).toList();
    }
    if (ayahId != null) data['ayah_id'] = ayahId;

    final response = await _dio.post<Map<String, dynamic>>(
      '/ai/recitation/assess-audio',
      data: FormData.fromMap(data),
      options: Options(contentType: Headers.multipartFormDataContentType),
    );

    return RecitationAssessment.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }
}
