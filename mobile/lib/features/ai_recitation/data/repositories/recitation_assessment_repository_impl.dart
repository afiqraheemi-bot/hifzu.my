import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/network/dio_provider.dart';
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
    String? ayahId,
  }) => _remote.assess(
    targetText: targetText,
    transcript: transcript,
    ayahId: ayahId,
  );
}

final recitationAssessmentRepositoryProvider =
    Provider<RecitationAssessmentRepository>((ref) {
      return RecitationAssessmentRepositoryImpl(
        RecitationAssessmentRemoteDataSource(ref.watch(dioProvider)),
      );
    });
