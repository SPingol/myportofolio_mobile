import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Portfolio education entry synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    this.id,
    required this.degree,
    required this.institution,
    required this.dateRange,
    this.descriptionHeader = 'Coursework:',
    required this.coursework,
    this.location = '',
    this.courseworkList = const [],
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String degree;
  final String institution;
  final String dateRange;

  @JsonKey(defaultValue: 'Coursework:')
  final String descriptionHeader;

  final String coursework;

  @JsonKey(defaultValue: '')
  final String location;

  @JsonKey(includeToJson: false, defaultValue: <String>[])
  final List<String> courseworkList;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
