import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'job_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class Job extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String company;

  @HiveField(3)
  final String location;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final List<String> requiredSkills;

  @HiveField(6)
  final String salaryRange;

  @HiveField(7)
  final String jobType; // full-time, part-time, remote

  @HiveField(8)
  final String experienceLevel; // junior, mid, senior

  @HiveField(9)
  final DateTime postedDate;

  @HiveField(10)
  final String category;

  @HiveField(11)
  bool isSaved;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.description,
    required this.requiredSkills,
    required this.salaryRange,
    required this.jobType,
    required this.experienceLevel,
    required this.postedDate,
    required this.category,
    this.isSaved = false,
  });

  factory Job.fromJson(Map<String, dynamic> json) => _$JobFromJson(json);
  Map<String, dynamic> toJson() => _$JobToJson(this);

  Job copyWith({
    String? id,
    String? title,
    String? company,
    String? location,
    String? description,
    List<String>? requiredSkills,
    String? salaryRange,
    String? jobType,
    String? experienceLevel,
    DateTime? postedDate,
    String? category,
    bool? isSaved,
  }) {
    return Job(
      id: id ?? this.id,
      title: title ?? this.title,
      company: company ?? this.company,
      location: location ?? this.location,
      description: description ?? this.description,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      salaryRange: salaryRange ?? this.salaryRange,
      jobType: jobType ?? this.jobType,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      postedDate: postedDate ?? this.postedDate,
      category: category ?? this.category,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
