class MurajaahDueEntry {
  const MurajaahDueEntry({
    required this.id,
    required this.ayahId,
    required this.surahId,
    required this.surahNumber,
    required this.ayahNumber,
    required this.ayahText,
    required this.surahName,
    required this.surahNameArabic,
    required this.nextRevisionAt,
    this.translation,
    this.retentionScore,
  });

  /// The `memorization_bank` row id.
  final String id;
  final String ayahId;
  final String surahId;
  final int surahNumber;
  final int ayahNumber;
  final String ayahText;
  final String surahName;
  final String surahNameArabic;
  final DateTime nextRevisionAt;
  final String? translation;

  /// 0-100 retention score, if the backend has computed one yet.
  final double? retentionScore;

  factory MurajaahDueEntry.fromJson(Map<String, dynamic> json) {
    final ayah = json['ayah'] as Map<String, dynamic>;
    final surah = json['surah'] as Map<String, dynamic>;

    return MurajaahDueEntry(
      id: json['id'] as String,
      ayahId: json['ayah_id'] as String,
      surahId: surah['id'] as String,
      surahNumber: surah['surah_number'] as int,
      ayahNumber: ayah['ayah_number'] as int,
      ayahText: ayah['text_uthmani'] as String,
      translation: ayah['text_translation'] as String?,
      surahName: surah['name_transliteration'] as String,
      surahNameArabic: surah['name_arabic'] as String,
      nextRevisionAt: DateTime.parse(json['next_revision_at'] as String),
      retentionScore: (json['retention_score'] as num?)?.toDouble(),
    );
  }
}
