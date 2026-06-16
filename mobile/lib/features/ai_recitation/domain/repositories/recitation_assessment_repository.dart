import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

abstract interface class RecitationAssessmentRepository {
  Future<RecitationAssessment> assess({
    required String targetText,
    required String transcript,
    String? ayahId,
  });
}
