class RecitationAssessment {
  const RecitationAssessment({
    required this.targetText,
    required this.transcript,
    required this.accuracyScore,
    required this.words,
    required this.errors,
  });

  final String targetText;
  final String transcript;
  final double accuracyScore;
  final List<RecitationWordAssessment> words;
  final List<RecitationErrorLocation> errors;

  factory RecitationAssessment.fromJson(Map<String, dynamic> json) {
    return RecitationAssessment(
      targetText: json['target_text'] as String,
      transcript: json['transcript'] as String,
      accuracyScore: (json['accuracy_score'] as num).toDouble(),
      words: (json['words'] as List<dynamic>)
          .map(
            (item) =>
                RecitationWordAssessment.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      errors: (json['errors'] as List<dynamic>)
          .map(
            (item) =>
                RecitationErrorLocation.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class RecitationWordAssessment {
  const RecitationWordAssessment({
    required this.index,
    required this.isCorrect,
    this.target,
    this.spoken,
  });

  final int index;
  final String? target;
  final String? spoken;
  final bool isCorrect;

  factory RecitationWordAssessment.fromJson(Map<String, dynamic> json) {
    return RecitationWordAssessment(
      index: json['index'] as int,
      target: json['target'] as String?,
      spoken: json['spoken'] as String?,
      isCorrect: json['is_correct'] as bool,
    );
  }
}

class RecitationErrorLocation {
  const RecitationErrorLocation({
    required this.index,
    this.target,
    this.spoken,
  });

  final int index;
  final String? target;
  final String? spoken;

  factory RecitationErrorLocation.fromJson(Map<String, dynamic> json) {
    return RecitationErrorLocation(
      index: json['index'] as int,
      target: json['target'] as String?,
      spoken: json['spoken'] as String?,
    );
  }
}
