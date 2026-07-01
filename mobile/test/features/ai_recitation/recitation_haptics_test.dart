import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_haptics.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

RecitationAssessment _assessment({
  List<RecitationErrorLocation> errors = const [],
  List<RecitationWordAssessment> words = const [],
  List<RecitationAyahAssessment> ayahs = const [],
}) {
  return RecitationAssessment(
    targetText: 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ',
    transcript: 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ',
    accuracyScore: 100,
    words: words,
    errors: errors,
    ayahs: ayahs,
  );
}

void main() {
  group('RecitationHapticPolicy', () {
    test('vibrates for skipped ayah', () {
      final assessment = _assessment(
        ayahs: const [
          RecitationAyahAssessment(
            ayah: 1,
            targetText: 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ',
            spokenText: '',
            status: 'unread',
            confidence: 0,
            words: [],
            errors: [],
          ),
        ],
      );

      expect(RecitationHapticPolicy.shouldVibrate(assessment), isTrue);
    });

    test('vibrates for critical missing word', () {
      final assessment = _assessment(
        errors: const [
          RecitationErrorLocation(
            index: 2,
            target: 'أَحَدٌ',
            errorType: 'missing_word',
            severity: 'critical',
          ),
        ],
      );

      expect(RecitationHapticPolicy.shouldVibrate(assessment), isTrue);
    });

    test('does not vibrate for low confidence uncertainty', () {
      final assessment = _assessment(
        errors: const [
          RecitationErrorLocation(
            index: 1,
            target: 'اللَّهُ',
            spoken: 'اللَّهُ',
            errorType: 'low_confidence',
            severity: 'warning',
            confidence: 0.42,
          ),
        ],
      );

      expect(RecitationHapticPolicy.shouldVibrate(assessment), isFalse);
    });

    test('does not vibrate for advisory tajwid notes only', () {
      const note = RecitationTajwidNote(
        index: 1,
        target: 'جَاءَ',
        spoken: 'جا',
        noteType: 'mad_advisory',
      );
      final assessment = RecitationAssessment(
        targetText: 'إِذَا جَاءَ نَصْرُ اللَّهِ',
        transcript: 'إِذَا جَاءَ نَصْرُ اللَّهِ',
        accuracyScore: 96,
        words: const [],
        errors: const [],
        tajwidNotes: const [note],
      );

      expect(RecitationHapticPolicy.shouldVibrate(assessment), isFalse);
    });
  });
}
