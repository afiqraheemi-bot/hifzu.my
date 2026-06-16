class Surah {
  const Surah({
    required this.id,
    required this.number,
    required this.nameArabic,
    required this.name,
    required this.ayahCount,
  });

  final String id;
  final int number;
  final String nameArabic;
  final String name;
  final int ayahCount;

  factory Surah.fromJson(Map<String, dynamic> json) => Surah(
    id: json['id'] as String,
    number: json['surah_number'] as int,
    nameArabic: json['name_arabic'] as String,
    name: json['name_transliteration'] as String,
    ayahCount: json['ayah_count'] as int,
  );
}

class Ayah {
  const Ayah({
    required this.id,
    required this.number,
    required this.text,
    this.translation,
    this.audioUrl,
  });

  final String id;
  final int number;
  final String text;
  final String? translation;
  final String? audioUrl;

  factory Ayah.fromJson(Map<String, dynamic> json) => Ayah(
    id: json['id'] as String,
    number: json['ayah_number'] as int,
    text: json['text_uthmani'] as String,
    translation: json['text_translation'] as String?,
    audioUrl: json['audio_url'] as String?,
  );
}
