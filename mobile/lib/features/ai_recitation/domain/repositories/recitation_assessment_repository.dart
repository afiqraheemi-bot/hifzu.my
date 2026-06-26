import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

abstract interface class RecitationAssessmentRepository {
  Future<RecitationAssessment> assess({
    required String targetText,
    required String transcript,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
    RecitationSpeechMetadata? speechMetadata,
  });

  Future<RecitationAssessment> assessAudio({
    required String targetText,
    required RecordedRecitationAudio audio,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
  });
}
