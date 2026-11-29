import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Pilihan kategori, sama dengan `Experience.EXPERIENCE_CHOICES` di Django.
const Map<String, String> experienceCategories = {
  'internship': 'Internship',
  'research': 'Research',
  'volunteer': 'Volunteer',
  'part-time': 'Part-Time',
  'full-time': 'Full-Time',
  'freelance': 'Freelance',
};

/// Pengalaman portofolio yang disinkronkan dengan `ExperienceSerializer` DRF.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    this.category = 'full-time',
    this.thumbnail = '',
    this.endedAt,
    this.id,
    this.startedAt,
    this.isOngoing = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  /// Field yang ditetapkan server (read-only) tidak ikut dikirim saat POST.
  @JsonKey(includeToJson: false)
  final String? id;
  @JsonKey(includeToJson: false)
  final DateTime? startedAt;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  final String title;
  final String description;
  @JsonKey(defaultValue: 'full-time')
  final String category;
  @JsonKey(defaultValue: '')
  final String thumbnail;
  final DateTime? endedAt;

  /// Label kategori yang mudah dibaca, misalnya `Part-Time`.
  String get categoryLabel => experienceCategories[category] ?? category;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
