class Mission {
  const Mission({
    required this.id,
    required this.title,
    required this.status,
    required this.surahs,
    this.dueDate,
  });
  final String id;
  final String title;
  final String status;
  final List<MissionSurah> surahs;
  final DateTime? dueDate;

  factory Mission.fromJson(Map<String, dynamic> json) => Mission(
    id: json['id'] as String,
    title: json['title'] as String,
    status: json['status'] as String,
    dueDate: json['due_date'] == null
        ? null
        : DateTime.parse(json['due_date'] as String),
    surahs: (json['surahs'] as List<dynamic>? ?? const [])
        .map((item) => MissionSurah.fromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

class MissionSurah {
  const MissionSurah({
    required this.surahId,
    required this.startAyah,
    required this.endAyah,
    required this.name,
    this.surahNumber,
  });

  final String surahId;
  final int? surahNumber;
  final int startAyah;
  final int endAyah;
  final String name;

  factory MissionSurah.fromJson(Map<String, dynamic> json) {
    final surah = json['surah'] as Map<String, dynamic>? ?? const {};
    return MissionSurah(
      surahId: json['surah_id'] as String,
      startAyah: json['start_ayah'] as int,
      endAyah: json['end_ayah'] as int,
      name: surah['name_transliteration'] as String? ?? 'Surah',
      surahNumber: surah['surah_number'] as int?,
    );
  }
}
