// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_model.dart';

class SkillAdapter extends TypeAdapter<Skill> {
  @override
  final int typeId = 1;

  @override
  Skill read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Skill(
      id: fields[0] as String,
      name: fields[1] as String,
      category: fields[2] as String,
      proficiencyLevel: fields[3] as int,
      isUserSkill: fields[4] as bool,
      demandScore: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Skill obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.proficiencyLevel)
      ..writeByte(4)
      ..write(obj.isUserSkill)
      ..writeByte(5)
      ..write(obj.demandScore);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

Skill _$SkillFromJson(Map<String, dynamic> json) => Skill(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      proficiencyLevel: json['proficiencyLevel'] as int? ?? 1,
      isUserSkill: json['isUserSkill'] as bool? ?? false,
      demandScore: json['demandScore'] as int? ?? 0,
    );

Map<String, dynamic> _$SkillToJson(Skill instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category': instance.category,
      'proficiencyLevel': instance.proficiencyLevel,
      'isUserSkill': instance.isUserSkill,
      'demandScore': instance.demandScore,
    };
