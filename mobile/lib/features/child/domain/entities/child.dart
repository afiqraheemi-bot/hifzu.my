class Child {
  const Child({
    required this.id,
    required this.name,
    required this.totalXp,
    required this.learningLevel,
    this.dateOfBirth,
    this.gender,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final int totalXp;
  final String learningLevel;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? avatarUrl;

  factory Child.fromJson(Map<String, dynamic> json) => Child(
    id: json['id'] as String,
    name: json['name'] as String,
    totalXp: json['total_xp'] as int? ?? 0,
    learningLevel: json['learning_level'] as String? ?? 'beginner',
    dateOfBirth: json['date_of_birth'] == null
        ? null
        : DateTime.parse(json['date_of_birth'] as String),
    gender: json['gender'] as String?,
    avatarUrl: json['avatar_url'] as String?,
  );
}
