import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'course_model.g.dart';

/// Difficulty level enum for a course/training
@HiveType(typeId: 3)
enum DifficultyLevel {
  @HiveField(0)
  beginner,
  @HiveField(1)
  intermediate,
  @HiveField(2)
  advanced,
}

/// Represents a skill + its recommended course/training (API 2 response)
@HiveType(typeId: 2)
@JsonSerializable()
class CourseRecommendation extends HiveObject {
  @HiveField(0)
  final String id;

  /// Skill Name  – e.g. "Flutter"
  @HiveField(1)
  final String skillName;

  /// Skill Category – e.g. "Mobile Development"
  @HiveField(2)
  final String skillCategory;

  /// Recommended Course / Training – e.g. "The Complete Flutter Bootcamp"
  @HiveField(3)
  final String recommendedCourse;

  /// Course provider – e.g. "Udemy", "Coursera", "YouTube"
  @HiveField(4)
  final String courseProvider;

  /// Duration – e.g. "20 hours", "6 weeks"
  @HiveField(5)
  final String duration;

  /// Difficulty Level
  @HiveField(6)
  final DifficultyLevel difficultyLevel;

  /// Course URL (optional)
  @HiveField(7)
  final String? courseUrl;

  CourseRecommendation({
    required this.id,
    required this.skillName,
    required this.skillCategory,
    required this.recommendedCourse,
    required this.courseProvider,
    required this.duration,
    required this.difficultyLevel,
    this.courseUrl,
  });

  factory CourseRecommendation.fromJson(Map<String, dynamic> json) =>
      _$CourseRecommendationFromJson(json);
  Map<String, dynamic> toJson() => _$CourseRecommendationToJson(this);
}
