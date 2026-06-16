class HafazanSession {
  const HafazanSession({
    required this.id,
    required this.status,
    required this.xpEarned,
    required this.startAyah,
    required this.endAyah,
    required this.repetitions,
    this.accuracyScore,
  });
  final String id;
  final String status;
  final int xpEarned;
  final int startAyah;
  final int endAyah;
  final int repetitions;
  final double? accuracyScore;

  factory HafazanSession.fromJson(Map<String, dynamic> json) => HafazanSession(
    id: json['id'] as String,
    status: json['status'] as String,
    xpEarned: json['xp_earned'] as int? ?? 0,
    startAyah: json['start_ayah'] as int,
    endAyah: json['end_ayah'] as int,
    repetitions: json['repetitions'] as int? ?? 0,
    accuracyScore: (json['accuracy_score'] as num?)?.toDouble(),
  );
}
