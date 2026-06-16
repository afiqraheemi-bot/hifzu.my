class BankEntry {
  const BankEntry({
    required this.id,
    required this.status,
    required this.ayahId,
    required this.surahId,
    required this.surahNumber,
    required this.surahAyahCount,
    required this.ayahNumber,
    required this.ayahText,
    required this.surahName,
    required this.surahNameArabic,
    required this.nextRevisionAt,
    this.translation,
    this.retentionScore,
  });

  final String id;
  final String status;
  final String ayahId;
  final String surahId;
  final int surahNumber;
  final int surahAyahCount;
  final int ayahNumber;
  final String ayahText;
  final String surahName;
  final String surahNameArabic;

  /// When this ayah is next due for Murajaah, if scheduled yet.
  final DateTime? nextRevisionAt;
  final String? translation;

  /// 0-100 retention score, if the backend has computed one yet.
  final double? retentionScore;

  factory BankEntry.fromJson(Map<String, dynamic> json) {
    final ayah = json['ayah'] as Map<String, dynamic>;
    final surah = json['surah'] as Map<String, dynamic>;
    final nextRevisionAt = json['next_revision_at'] as String?;

    return BankEntry(
      id: json['id'] as String,
      status: json['memorization_status'] as String,
      ayahId: json['ayah_id'] as String,
      surahId: surah['id'] as String,
      surahNumber: surah['surah_number'] as int,
      surahAyahCount: surah['ayah_count'] as int,
      ayahNumber: ayah['ayah_number'] as int,
      ayahText: ayah['text_uthmani'] as String,
      translation: ayah['text_translation'] as String?,
      surahName: surah['name_transliteration'] as String,
      surahNameArabic: surah['name_arabic'] as String,
      nextRevisionAt: nextRevisionAt == null
          ? null
          : DateTime.parse(nextRevisionAt),
      retentionScore: (json['retention_score'] as num?)?.toDouble(),
    );
  }
}
