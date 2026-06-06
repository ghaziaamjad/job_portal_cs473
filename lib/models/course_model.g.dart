// GENERATED CODE – DO NOT MODIFY BY HAND
// ignore_for_file: type=lint

part of 'course_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CourseRecommendationAdapter extends TypeAdapter<CourseRecommendation> {
  @override
  final int typeId = 2;

  @override
  CourseRecommendation read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CourseRecommendation(
      id: fields[0] as String,
      skillName: fields[1] as String,
      skillCategory: fields[2] as String,
      recommendedCourse: fields[3] as String,
      courseProvider: fields[4] as String,
      duration: fields[5] as String,
      difficultyLevel: fields[6] as DifficultyLevel,
      courseUrl: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CourseRecommendation obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.skillName)
      ..writeByte(2)
      ..write(obj.skillCategory)
      ..writeByte(3)
      ..write(obj.recommendedCourse)
      ..writeByte(4)
      ..write(obj.courseProvider)
      ..writeByte(5)
      ..write(obj.duration)
      ..writeByte(6)
      ..write(obj.difficultyLevel)
      ..writeByte(7)
      ..write(obj.courseUrl);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CourseRecommendationAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}

class DifficultyLevelAdapter extends TypeAdapter<DifficultyLevel> {
  @override
  final int typeId = 3;

  @override
  DifficultyLevel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DifficultyLevel.beginner;
      case 1:
        return DifficultyLevel.intermediate;
      case 2:
        return DifficultyLevel.advanced;
      default:
        return DifficultyLevel.beginner;
    }
  }

  @override
  void write(BinaryWriter writer, DifficultyLevel obj) {
    switch (obj) {
      case DifficultyLevel.beginner:
        writer.writeByte(0);
        break;
      case DifficultyLevel.intermediate:
        writer.writeByte(1);
        break;
      case DifficultyLevel.advanced:
        writer.writeByte(2);
        break;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DifficultyLevelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CourseRecommendation _$CourseRecommendationFromJson(
        Map<String, dynamic> json) =>
    CourseRecommendation(
      id: json['id'] as String,
      skillName: json['skillName'] as String,
      skillCategory: json['skillCategory'] as String,
      recommendedCourse: json['recommendedCourse'] as String,
      courseProvider: json['courseProvider'] as String,
      duration: json['duration'] as String,
      difficultyLevel:
          $enumDecode(_$DifficultyLevelEnumMap, json['difficultyLevel']),
      courseUrl: json['courseUrl'] as String?,
    );

Map<String, dynamic> _$CourseRecommendationToJson(
        CourseRecommendation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'skillName': instance.skillName,
      'skillCategory': instance.skillCategory,
      'recommendedCourse': instance.recommendedCourse,
      'courseProvider': instance.courseProvider,
      'duration': instance.duration,
      'difficultyLevel': _$DifficultyLevelEnumMap[instance.difficultyLevel]!,
      'courseUrl': instance.courseUrl,
    };

const _$DifficultyLevelEnumMap = {
  DifficultyLevel.beginner: 'beginner',
  DifficultyLevel.intermediate: 'intermediate',
  DifficultyLevel.advanced: 'advanced',
};
