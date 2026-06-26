import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/data/datasources/recitation_assessment_remote_data_source.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/repositories/recitation_assessment_repository.dart';

class RecitationAssessmentRepositoryImpl
    implements RecitationAssessmentRepository {
  RecitationAssessmentRepositoryImpl(this._remote);

  final RecitationAssessmentRemoteDataSource _remote;

  @override
  Future<RecitationAssessment> assess({
    required String targetText,
    required String transcript,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
    RecitationSpeechMetadata? speechMetadata,
  }) => _remote.assess(
    targetText: targetText,
    transcript: transcript,
    targetAyahs: targetAyahs,
    surahNumber: surahNumber,
    ayahNumber: ayahNumber,
    ayahId: ayahId,
    speechMetadata: speechMetadata,
  );

  @override
  Future<RecitationAssessment> assessAudio({
    required String targetText,
    required RecordedRecitationAudio audio,
    List<RecitationTargetAyah> targetAyahs = const [],
    int? surahNumber,
    int? ayahNumber,
    String? ayahId,
  }) => _remote.assessAudio(
    targetText: targetText,
    audio: audio,
    targetAyahs: targetAyahs,
    surahNumber: surahNumber,
    ayahNumber: ayahNumber,
    ayahId: ayahId,
  );
}

final recitationAssessmentRepositoryProvider =
    Provider<RecitationAssessmentRepository>((ref) {
      return RecitationAssessmentRepositoryImpl(
        RecitationAssessmentRemoteDataSource(ref.watch(dioProvider)),
      );
    });
