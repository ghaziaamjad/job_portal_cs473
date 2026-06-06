// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class JobAdapter extends TypeAdapter<Job> {
  @override
  final int typeId = 0;

  @override
  Job read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Job(
      id: fields[0] as String,
      title: fields[1] as String,
      company: fields[2] as String,
      location: fields[3] as String,
      description: fields[4] as String,
      requiredSkills: (fields[5] as List).cast<String>(),
      salaryRange: fields[6] as String,
      jobType: fields[7] as String,
      experienceLevel: fields[8] as String,
      postedDate: fields[9] as DateTime,
      category: fields[10] as String,
      isSaved: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Job obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.company)
      ..writeByte(3)
      ..write(obj.location)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.requiredSkills)
      ..writeByte(6)
      ..write(obj.salaryRange)
      ..writeByte(7)
      ..write(obj.jobType)
      ..writeByte(8)
      ..write(obj.experienceLevel)
      ..writeByte(9)
      ..write(obj.postedDate)
      ..writeByte(10)
      ..write(obj.category)
      ..writeByte(11)
      ..write(obj.isSaved);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Job _$JobFromJson(Map<String, dynamic> json) => Job(
      id: json['id'] as String,
      title: json['title'] as String,
      company: json['company'] as String,
      location: json['location'] as String,
      description: json['description'] as String,
      requiredSkills: (json['requiredSkills'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      salaryRange: json['salaryRange'] as String,
      jobType: json['jobType'] as String,
      experienceLevel: json['experienceLevel'] as String,
      postedDate: DateTime.parse(json['postedDate'] as String),
      category: json['category'] as String,
      isSaved: json['isSaved'] as bool? ?? false,
    );

Map<String, dynamic> _$JobToJson(Job instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'company': instance.company,
      'location': instance.location,
      'description': instance.description,
      'requiredSkills': instance.requiredSkills,
      'salaryRange': instance.salaryRange,
      'jobType': instance.jobType,
      'experienceLevel': instance.experienceLevel,
      'postedDate': instance.postedDate.toIso8601String(),
      'category': instance.category,
      'isSaved': instance.isSaved,
    };
