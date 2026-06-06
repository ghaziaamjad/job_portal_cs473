// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_model.dart';

class JobApplicationAdapter extends TypeAdapter<JobApplication> {
  @override
  final int typeId = 2;

  @override
  JobApplication read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JobApplication(
      id: fields[0] as String,
      jobId: fields[1] as String,
      jobTitle: fields[2] as String,
      company: fields[3] as String,
      appliedDate: fields[4] as DateTime,
      status: fields[5] as ApplicationStatus,
      notes: fields[6] as String?,
      lastUpdated: fields[7] as DateTime?,
      interviewDate: fields[8] as String?,
      isSynced: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, JobApplication obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.jobId)
      ..writeByte(2)
      ..write(obj.jobTitle)
      ..writeByte(3)
      ..write(obj.company)
      ..writeByte(4)
      ..write(obj.appliedDate)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.lastUpdated)
      ..writeByte(8)
      ..write(obj.interviewDate)
      ..writeByte(9)
      ..write(obj.isSynced);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobApplicationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ApplicationStatusAdapter extends TypeAdapter<ApplicationStatus> {
  @override
  final int typeId = 3;

  @override
  ApplicationStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ApplicationStatus.applied;
      case 1:
        return ApplicationStatus.screening;
      case 2:
        return ApplicationStatus.interview;
      case 3:
        return ApplicationStatus.offer;
      case 4:
        return ApplicationStatus.rejected;
      case 5:
        return ApplicationStatus.withdrawn;
      default:
        return ApplicationStatus.applied;
    }
  }

  @override
  void write(BinaryWriter writer, ApplicationStatus obj) {
    switch (obj) {
      case ApplicationStatus.applied:
        writer.writeByte(0);
        break;
      case ApplicationStatus.screening:
        writer.writeByte(1);
        break;
      case ApplicationStatus.interview:
        writer.writeByte(2);
        break;
      case ApplicationStatus.offer:
        writer.writeByte(3);
        break;
      case ApplicationStatus.rejected:
        writer.writeByte(4);
        break;
      case ApplicationStatus.withdrawn:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApplicationStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

JobApplication _$JobApplicationFromJson(Map<String, dynamic> json) =>
    JobApplication(
      id: json['id'] as String,
      jobId: json['jobId'] as String,
      jobTitle: json['jobTitle'] as String,
      company: json['company'] as String,
      appliedDate: DateTime.parse(json['appliedDate'] as String),
      status: $enumDecodeNullable(_$ApplicationStatusEnumMap, json['status']) ??
          ApplicationStatus.applied,
      notes: json['notes'] as String?,
      lastUpdated: json['lastUpdated'] == null
          ? null
          : DateTime.parse(json['lastUpdated'] as String),
      interviewDate: json['interviewDate'] as String?,
      isSynced: json['isSynced'] as bool? ?? false,
    );

Map<String, dynamic> _$JobApplicationToJson(JobApplication instance) =>
    <String, dynamic>{
      'id': instance.id,
      'jobId': instance.jobId,
      'jobTitle': instance.jobTitle,
      'company': instance.company,
      'appliedDate': instance.appliedDate.toIso8601String(),
      'status': _$ApplicationStatusEnumMap[instance.status]!,
      'notes': instance.notes,
      'lastUpdated': instance.lastUpdated?.toIso8601String(),
      'interviewDate': instance.interviewDate,
      'isSynced': instance.isSynced,
    };

const _$ApplicationStatusEnumMap = {
  ApplicationStatus.applied: 'applied',
  ApplicationStatus.screening: 'screening',
  ApplicationStatus.interview: 'interview',
  ApplicationStatus.offer: 'offer',
  ApplicationStatus.rejected: 'rejected',
  ApplicationStatus.withdrawn: 'withdrawn',
};

T? $enumDecodeNullable<T>(Map<T, dynamic> enumValues, dynamic source) {
  if (source == null) return null;
  return enumValues.entries
      .singleWhere((e) => e.value == source,
          orElse: () => throw ArgumentError('$source is not in enum'))
      .key;
}
