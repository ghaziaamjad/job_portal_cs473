import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'application_model.g.dart';

enum ApplicationStatus { applied, screening, interview, offer, rejected, withdrawn }

@HiveType(typeId: 2)
@JsonSerializable()
class JobApplication extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String jobId;

  @HiveField(2)
  final String jobTitle;

  @HiveField(3)
  final String company;

  @HiveField(4)
  final DateTime appliedDate;

  @HiveField(5)
  ApplicationStatus status;

  @HiveField(6)
  String? notes;

  @HiveField(7)
  DateTime? lastUpdated;

  @HiveField(8)
  String? interviewDate;

  @HiveField(9)
  bool isSynced; // for offline support

  JobApplication({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.company,
    required this.appliedDate,
    this.status = ApplicationStatus.applied,
    this.notes,
    this.lastUpdated,
    this.interviewDate,
    this.isSynced = false,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) =>
      _$JobApplicationFromJson(json);
  Map<String, dynamic> toJson() => _$JobApplicationToJson(this);

  String get statusText {
    switch (status) {
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.screening:
        return 'Screening';
      case ApplicationStatus.interview:
        return 'Interview';
      case ApplicationStatus.offer:
        return 'Offer Received';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.withdrawn:
        return 'Withdrawn';
    }
  }
}
