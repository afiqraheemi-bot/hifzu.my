import 'package:hifzu_mobile/features/hafazan/domain/entities/quran.dart';

enum MissionSurahStatus {
  available,
  activeMission,
  fullyMemorized,
  partiallyMemorized,
}

class MissionAyahRange {
  const MissionAyahRange({required this.start, required this.end});

  final int start;
  final int end;

  bool overlaps(int rangeStart, int rangeEnd) =>
      start <= rangeEnd && end >= rangeStart;

  factory MissionAyahRange.fromJson(Map<String, dynamic> json) =>
      MissionAyahRange(
        start: json['start_ayah'] as int,
        end: json['end_ayah'] as int,
      );
}

class MissionSurahOption {
  const MissionSurahOption({
    required this.surah,
    required this.status,
    this.activeMissionRanges = const [],
    this.memorizedAyahNumbers = const {},
  });

  final Surah surah;
  final MissionSurahStatus status;
  final List<MissionAyahRange> activeMissionRanges;
  final Set<int> memorizedAyahNumbers;

  factory MissionSurahOption.fromJson(Map<String, dynamic> json) =>
      MissionSurahOption(
        surah: Surah.fromJson(json),
        status: switch (json['availability_status'] as String?) {
          'active_mission' => MissionSurahStatus.activeMission,
          'fully_memorized' => MissionSurahStatus.fullyMemorized,
          'partially_memorized' => MissionSurahStatus.partiallyMemorized,
          _ => MissionSurahStatus.available,
        },
        activeMissionRanges: (json['active_mission_ranges'] as List<dynamic>)
            .map(
              (range) =>
                  MissionAyahRange.fromJson(range as Map<String, dynamic>),
            )
            .toList(),
        memorizedAyahNumbers: (json['memorized_ayah_numbers'] as List<dynamic>)
            .cast<int>()
            .toSet(),
      );

  bool isAyahAvailable(int ayah) =>
      !memorizedAyahNumbers.contains(ayah) &&
      !activeMissionRanges.any((range) => range.overlaps(ayah, ayah));

  MissionAyahRange? get firstAvailableRange {
    int? start;
    for (var ayah = 1; ayah <= surah.ayahCount; ayah++) {
      if (isAyahAvailable(ayah)) {
        start ??= ayah;
      } else if (start != null) {
        return MissionAyahRange(start: start, end: ayah - 1);
      }
    }
    return start == null
        ? null
        : MissionAyahRange(start: start, end: surah.ayahCount);
  }

  String? rangeError(int start, int end) {
    if (activeMissionRanges.any((range) => range.overlaps(start, end))) {
      return 'Julat ayat ini sudah berada dalam misi.';
    }
    if (memorizedAyahNumbers.any((ayah) => ayah >= start && ayah <= end)) {
      return 'Julat ayat ini telah dihafal.';
    }
    return null;
  }
}
