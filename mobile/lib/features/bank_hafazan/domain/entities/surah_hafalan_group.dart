import 'package:hifzu_mobile/core/widgets/hifzu_status_pill.dart';
import 'package:hifzu_mobile/features/bank_hafazan/domain/entities/bank_entry.dart';

class SurahHafalanGroup {
  const SurahHafalanGroup({
    required this.number,
    required this.name,
    required this.entries,
  });

  final int number;
  final String name;
  final List<BankEntry> entries;

  String get surahId => entries.first.surahId;
  int get totalAyahs => entries.first.surahAyahCount;

  String get rangeLabel {
    final numbers = entries.map((entry) => entry.ayahNumber).toList();
    if (numbers.length == 1) return 'Ayah ${numbers.first}';
    return 'Ayah ${numbers.first}-${numbers.last}';
  }

  double? get averageRetention {
    final scores = entries
        .map((entry) => entry.retentionScore)
        .whereType<double>()
        .toList();
    if (scores.isEmpty) return null;
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  DateTime? get nextRevision {
    final dates =
        entries
            .map((entry) => entry.nextRevisionAt)
            .whereType<DateTime>()
            .toList()
          ..sort();
    return dates.isEmpty ? null : dates.first;
  }

  String get nextRevisionLabel {
    final date = nextRevision;
    if (date == null) return 'Belum dijadual';
    final now = DateTime.now();
    final days = DateTime(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (days < 0) return 'Perlu diulang';
    if (days == 0) return 'Hari ini';
    if (days == 1) return 'Esok';
    return '$days hari lagi';
  }

  String get highestStatus {
    const rank = {'learning': 0, 'weak': 1, 'memorized': 2, 'mastered': 3};
    return entries
        .map((entry) => entry.status)
        .reduce(
          (current, next) =>
              (rank[next] ?? 0) > (rank[current] ?? 0) ? next : current,
        );
  }

  String get highestStatusLabel => switch (highestStatus) {
    'mastered' => 'Mastered',
    'memorized' => 'Memorized',
    'weak' => 'Needs review',
    _ => 'Learning',
  };

  HifzuPillTone get statusTone => switch (highestStatus) {
    'mastered' || 'memorized' => HifzuPillTone.success,
    'weak' => HifzuPillTone.danger,
    _ => HifzuPillTone.warning,
  };

  static List<SurahHafalanGroup> fromEntries(List<BankEntry> entries) {
    final sorted = [...entries]
      ..sort((a, b) {
        final surah = a.surahNumber.compareTo(b.surahNumber);
        return surah != 0 ? surah : a.ayahNumber.compareTo(b.ayahNumber);
      });
    final grouped = <String, List<BankEntry>>{};
    for (final entry in sorted) {
      grouped.putIfAbsent(entry.surahId, () => []).add(entry);
    }
    return grouped.values
        .map(
          (items) => SurahHafalanGroup(
            number: items.first.surahNumber,
            name: items.first.surahName,
            entries: items,
          ),
        )
        .toList()
      ..sort((a, b) => a.number.compareTo(b.number));
  }
}
