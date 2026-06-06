import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'skill_model.g.dart';

@HiveType(typeId: 1)
@JsonSerializable()
class Skill extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String category; // Programming, Design, Management, etc.

  @HiveField(3)
  int proficiencyLevel; // 1-5

  @HiveField(4)
  final bool isUserSkill; // true = user has this skill

  @HiveField(5)
  int demandScore; // How many jobs require this skill

  Skill({
    required this.id,
    required this.name,
    required this.category,
    this.proficiencyLevel = 1,
    this.isUserSkill = false,
    this.demandScore = 0,
  });

  factory Skill.fromJson(Map<String, dynamic> json) => _$SkillFromJson(json);
  Map<String, dynamic> toJson() => _$SkillToJson(this);
}
