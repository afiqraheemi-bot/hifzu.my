class RevisionSession {
  const RevisionSession({
    required this.id,
    required this.status,
    required this.type,
    this.xpEarned = 0,
    this.accuracyScore,
  });
  final String id;
  final String status;
  final String type;
  final int xpEarned;
  final double? accuracyScore;

  factory RevisionSession.fromJson(Map<String, dynamic> json) =>
      RevisionSession(
        id: json['id'] as String,
        status: json['status'] as String,
        type: json['murajaah_type'] as String,
        xpEarned: json['xp_earned'] as int? ?? 0,
        accuracyScore: (json['accuracy_score'] as num?)?.toDouble(),
      );
}
