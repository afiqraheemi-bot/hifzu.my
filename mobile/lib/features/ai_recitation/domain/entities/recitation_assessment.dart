class RecitationAssessment {
  const RecitationAssessment({
    required this.targetText,
    required this.transcript,
    required this.accuracyScore,
    required this.words,
    required this.errors,
    this.ayahs = const [],
    this.tajwidNotes = const [],
    this.tajwidEngineStatus = 'advisory_only',
    this.tajwidDisclaimer,
    this.usedBrowserSttFallback = false,
  });

  final String targetText;
  final String transcript;
  final double accuracyScore;
  final List<RecitationWordAssessment> words;
  final List<RecitationErrorLocation> errors;
  final List<RecitationAyahAssessment> ayahs;
  final List<RecitationTajwidNote> tajwidNotes;
  final String tajwidEngineStatus;
  final String? tajwidDisclaimer;
  /// True when the result was produced via browser Web Speech API fallback
  /// rather than the backend audio assessment pipeline. Set by the Flutter
  /// recording layer — not persisted in or parsed from the API response.
  final bool usedBrowserSttFallback;

  RecitationAssessment copyWith({bool? usedBrowserSttFallback}) {
    return RecitationAssessment(
      targetText: targetText,
      transcript: transcript,
      accuracyScore: accuracyScore,
      words: words,
      errors: errors,
      ayahs: ayahs,
      tajwidNotes: tajwidNotes,
      tajwidEngineStatus: tajwidEngineStatus,
      tajwidDisclaimer: tajwidDisclaimer,
      usedBrowserSttFallback:
          usedBrowserSttFallback ?? this.usedBrowserSttFallback,
    );
  }

  factory RecitationAssessment.fromJson(Map<String, dynamic> json) {
    return RecitationAssessment(
      targetText: json['target_text'] as String,
      transcript: json['transcript'] as String,
      accuracyScore: (json['accuracy_score'] as num).toDouble(),
      tajwidEngineStatus:
          json['tajwid_engine_status'] as String? ?? 'advisory_only',
      tajwidDisclaimer: json['tajwid_disclaimer'] as String?,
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
      ayahs: (json['ayahs'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                RecitationAyahAssessment.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      tajwidNotes: (json['tajwid_notes'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                RecitationTajwidNote.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class RecitationSpeechMetadata {
  const RecitationSpeechMetadata({
    this.transcriptConfidence,
    this.alternatives = const [],
    this.words = const [],
    this.utterances = const [],
    this.duration,
  });

  final double? transcriptConfidence;
  final List<RecitationTranscriptAlternative> alternatives;
  final List<RecitationSpeechWord> words;
  final List<RecitationSpeechUtterance> utterances;
  final Duration? duration;

  bool get hasTimestamps =>
      words.any((word) => word.start != null && word.end != null);

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (transcriptConfidence != null) {
      data['transcript_confidence'] = transcriptConfidence;
    }
    if (alternatives.isNotEmpty) {
      data['transcript_alternatives'] = alternatives
          .map((alternative) => alternative.toJson())
          .toList();
    }
    if (words.isNotEmpty) {
      data['word_confidence'] = words
          .map((word) => {'word': word.text, 'confidence': word.confidence})
          .toList();

      final timedWords = words
          .where((word) => word.start != null && word.end != null)
          .toList();
      if (timedWords.isNotEmpty) {
        data['word_timestamps'] = timedWords
            .map(
              (word) => {
                'word': word.text,
                'start_ms': word.start!.inMilliseconds,
                'end_ms': word.end!.inMilliseconds,
              },
            )
            .toList();
      }
    }
    if (utterances.isNotEmpty) {
      data['utterance_timestamps'] = utterances
          .map((utterance) => utterance.toJson())
          .toList();
    }
    if (duration != null) {
      data['raw_audio_duration_ms'] = duration!.inMilliseconds;
    }

    return data;
  }
}

class RecitationTranscriptAlternative {
  const RecitationTranscriptAlternative({
    required this.transcript,
    this.confidence,
  });

  final String transcript;
  final double? confidence;

  Map<String, dynamic> toJson() => {
    'transcript': transcript,
    if (confidence != null) 'confidence': confidence,
  };
}

class RecitationSpeechWord {
  const RecitationSpeechWord({
    required this.text,
    this.start,
    this.end,
    this.confidence,
  });

  final String text;
  final Duration? start;
  final Duration? end;
  final double? confidence;
}

class RecitationSpeechUtterance {
  const RecitationSpeechUtterance({
    required this.text,
    required this.start,
    required this.end,
    this.confidence,
  });

  final String text;
  final Duration start;
  final Duration end;
  final double? confidence;

  Map<String, dynamic> toJson() => {
    'text': text,
    'start_ms': start.inMilliseconds,
    'end_ms': end.inMilliseconds,
    if (confidence != null) 'confidence': confidence,
  };
}

class RecitationTajwidNote {
  const RecitationTajwidNote({
    required this.index,
    required this.noteType,
    this.ayah,
    this.target,
    this.spoken,
  });

  final int index;
  final int? ayah;
  final String? target;
  final String? spoken;
  final String noteType;

  factory RecitationTajwidNote.fromJson(Map<String, dynamic> json) {
    return RecitationTajwidNote(
      index: json['index'] as int,
      ayah: json['ayah'] as int?,
      target: json['target'] as String?,
      spoken: json['spoken'] as String?,
      noteType: json['note_type'] as String? ?? 'harakat',
    );
  }
}

class RecitationTargetAyah {
  const RecitationTargetAyah({required this.ayah, required this.text});

  final int ayah;
  final String text;

  Map<String, dynamic> toJson() => {'ayah': ayah, 'text': text};
}

class RecitationWordAssessment {
  const RecitationWordAssessment({
    required this.index,
    required this.isCorrect,
    this.ayah,
    this.target,
    this.spoken,
    this.errorType,
    this.severity,
  });

  final int index;
  final int? ayah;
  final String? target;
  final String? spoken;
  final bool isCorrect;
  final String? errorType;
  final String? severity;

  factory RecitationWordAssessment.fromJson(Map<String, dynamic> json) {
    return RecitationWordAssessment(
      index: json['index'] as int,
      ayah: json['ayah'] as int?,
      target: json['target'] as String?,
      spoken: json['spoken'] as String?,
      isCorrect: json['is_correct'] as bool,
      errorType: json['error_type'] as String?,
      severity: json['severity'] as String?,
    );
  }
}

class RecitationErrorLocation {
  const RecitationErrorLocation({
    required this.index,
    this.ayah,
    this.target,
    this.spoken,
    this.errorType,
    this.severity,
    this.confidence,
  });

  final int index;
  final int? ayah;
  final String? target;
  final String? spoken;
  final String? errorType;
  final String? severity;
  final double? confidence;

  factory RecitationErrorLocation.fromJson(Map<String, dynamic> json) {
    return RecitationErrorLocation(
      index: json['index'] as int,
      ayah: json['ayah'] as int?,
      target: json['target'] as String?,
      spoken: json['spoken'] as String?,
      errorType: json['error_type'] as String?,
      severity: json['severity'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
    );
  }
}

class RecitationAyahAssessment {
  const RecitationAyahAssessment({
    required this.ayah,
    required this.targetText,
    required this.spokenText,
    required this.status,
    required this.confidence,
    required this.words,
    required this.errors,
    this.tajwidNotes = const [],
  });

  final int ayah;
  final String targetText;
  final String spokenText;
  final String status;
  final double confidence;
  final List<RecitationWordAssessment> words;
  final List<RecitationErrorLocation> errors;
  final List<RecitationTajwidNote> tajwidNotes;

  bool get isCorrect => status == 'correct';
  bool get isMinor =>
      status == 'partial' ||
      status == 'minor_issue' ||
      status == 'low_confidence';
  bool get isMajor => status == 'incorrect' || status == 'major_issue';
  bool get isUnread => status == 'unread';

  factory RecitationAyahAssessment.fromJson(Map<String, dynamic> json) {
    return RecitationAyahAssessment(
      ayah: json['ayah'] as int,
      targetText: json['target_text'] as String,
      spokenText: json['spoken_text'] as String? ?? '',
      status: json['status'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      words: (json['words'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                RecitationWordAssessment.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      errors: (json['errors'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                RecitationErrorLocation.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      tajwidNotes: (json['tajwid_notes'] as List<dynamic>? ?? const [])
          .map(
            (item) =>
                RecitationTajwidNote.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
