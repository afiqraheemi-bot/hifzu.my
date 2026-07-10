import 'package:hifzu_mobile/features/live_recitation/domain/models/live_recitation_session.dart';

class LearningFlowContract {
  const LearningFlowContract._({
    required this.mode,
    required this.returnsAccuracy,
  });

  factory LearningFlowContract.forMode(LiveRecitationMode mode) {
    return switch (mode) {
      LiveRecitationMode.mutalaah => const LearningFlowContract._(
        mode: LiveRecitationMode.mutalaah,
        returnsAccuracy: false,
      ),
      LiveRecitationMode.hafazan => const LearningFlowContract._(
        mode: LiveRecitationMode.hafazan,
        returnsAccuracy: true,
      ),
      LiveRecitationMode.murajaah => const LearningFlowContract._(
        mode: LiveRecitationMode.murajaah,
        returnsAccuracy: true,
      ),
    };
  }

  final LiveRecitationMode mode;
  final bool returnsAccuracy;

  String? resultPayload(int accuracy) {
    if (!returnsAccuracy) return null;
    return 'accuracy:$accuracy';
  }
}
