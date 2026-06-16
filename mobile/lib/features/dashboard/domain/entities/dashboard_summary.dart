class DashboardSummary {
  const DashboardSummary({
    required this.totalXp,
    required this.currentStreak,
    required this.masteredAyahs,
    required this.memorizedAyahs,
    required this.dueMurajaah,
  });
  final int totalXp;
  final int currentStreak;
  final int masteredAyahs;
  final int memorizedAyahs;
  final int dueMurajaah;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    final xp = json['xp'] as Map<String, dynamic>? ?? const {};
    final streak = json['streak'] as Map<String, dynamic>? ?? const {};
    final memorization =
        json['memorization'] as Map<String, dynamic>? ?? const {};
    final memorizedVerses =
        json['memorized_verses'] as Map<String, dynamic>? ?? const {};
    final murajaah = json['murajaah'] as Map<String, dynamic>? ?? const {};
    return DashboardSummary(
      totalXp: xp['total'] as int? ?? 0,
      currentStreak: streak['current'] as int? ?? 0,
      masteredAyahs: memorization['mastered_ayahs'] as int? ?? 0,
      memorizedAyahs: memorizedVerses['count'] as int? ?? 0,
      dueMurajaah: murajaah['due_today'] as int? ?? 0,
    );
  }
}
