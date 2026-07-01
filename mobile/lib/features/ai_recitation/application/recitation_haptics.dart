import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

abstract interface class RecitationHaptics {
  Future<void> notifyAssessment(RecitationAssessment assessment);
}

class SystemRecitationHaptics implements RecitationHaptics {
  const SystemRecitationHaptics();

  @override
  Future<void> notifyAssessment(RecitationAssessment assessment) async {
    if (!RecitationHapticPolicy.shouldVibrate(assessment)) return;
    await HapticFeedback.mediumImpact();
  }
}

abstract final class RecitationHapticPolicy {
  static const _criticalSeverities = {'critical', 'major', 'danger', 'red'};

  static const _criticalErrorTypes = {
    'skipped_ayah',
    'unread_ayah',
    'missing_word',
    'skipped_word',
    'incorrect_word',
    'wrong_word',
    'wrong_lafaz',
    'lafaz_mismatch',
    'word_order_wrong',
    'incorrect_sequence',
    'extra_word',
    'missing_letter',
    'skipped_letter',
    'incorrect_letter',
    'wrong_letter',
  };

  static bool shouldVibrate(RecitationAssessment assessment) {
    if (assessment.errors.any(_isCriticalError)) return true;
    if (assessment.words.any(_isCriticalWord)) return true;

    return assessment.ayahs.any(
      (ayah) =>
          ayah.isMajor ||
          ayah.isUnread ||
          ayah.errors.any(_isCriticalError) ||
          ayah.words.any(_isCriticalWord),
    );
  }

  static bool _isCriticalError(RecitationErrorLocation error) {
    return _isCritical(error.severity, error.errorType);
  }

  static bool _isCriticalWord(RecitationWordAssessment word) {
    if (word.isCorrect) return false;
    return _isCritical(word.severity, word.errorType);
  }

  static bool _isCritical(String? severity, String? errorType) {
    final normalizedSeverity = severity?.trim().toLowerCase();
    if (normalizedSeverity != null &&
        _criticalSeverities.contains(normalizedSeverity)) {
      return true;
    }

    final normalizedType = errorType?.trim().toLowerCase();
    return normalizedType != null &&
        _criticalErrorTypes.contains(normalizedType);
  }
}

final recitationHapticsProvider = Provider<RecitationHaptics>(
  (_) => const SystemRecitationHaptics(),
);
