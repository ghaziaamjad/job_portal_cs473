import 'package:flutter/foundation.dart';
import '../models/skill_model.dart';
import '../models/course_model.dart';
import '../models/job_model.dart';
import '../services/api_service.dart';
import '../database/local_database.dart';

class SkillProvider extends ChangeNotifier {
  final ApiService _apiService;
  final LocalDatabase _localDb;

  SkillProvider({
    required ApiService apiService,
    required LocalDatabase localDb,
  })  : _apiService = apiService,
        _localDb = localDb;

  List<Skill> _userSkills = [];
  List<Skill> _allSkills = [];
  List<CourseRecommendation> _allCourses = [];
  List<CourseRecommendation> _filteredCourses = [];
  bool _coursesLoading = false;
  String? _coursesError;
  Map<String, List<String>> _categorisedJobSkills = {};

  List<Skill> get userSkills => _userSkills;
  List<Skill> get allSkills => _allSkills;
  List<CourseRecommendation> get allCourses => _allCourses;
  List<CourseRecommendation> get filteredCourses => _filteredCourses;
  bool get coursesLoading => _coursesLoading;
  String? get coursesError => _coursesError;
  Map<String, List<String>> get categorisedJobSkills => _categorisedJobSkills;

  void initialize() {
    _allSkills = _getMockSkills();
    _userSkills = _allSkills
        .where((s) =>
            ['Flutter', 'Dart', 'Git', 'REST'].contains(s.name))
        .toList();
    for (final s in _userSkills) {
      s.proficiencyLevel = 3;
    }
    notifyListeners();
    fetchAllCourses();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // API 2 – Coursera Catalog  (offline-aware)
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> fetchAllCourses() async {
    _coursesLoading = true;
    _coursesError = null;
    notifyListeners();

    try {
      // Try live API first
      final online = await _apiService.fetchCourseRecommendations(limit: 50);
      if (online.isNotEmpty) {
        _allCourses = online;
        // Cache to SQLite for offline use
        await _localDb.insertCourses(online);
      } else {
        // Fall back to SQLite cache
        final cached = await _localDb.getAllCourses();
        _allCourses = cached.isNotEmpty ? cached : _apiService.getMockCourses();
      }
    } catch (_) {
      // Fully offline – load from SQLite
      try {
        final cached = await _localDb.getAllCourses();
        _allCourses = cached.isNotEmpty ? cached : _apiService.getMockCourses();
      } catch (_) {
        _allCourses = _apiService.getMockCourses();
      }
    } finally {
      _filteredCourses = List.from(_allCourses);
      _coursesLoading = false;
      notifyListeners();
    }
  }

  Future<List<CourseRecommendation>> fetchCoursesForMissingSkills(
      Job job) async {
    final analysis = analyzeSkillGap(job);
    if (analysis.missingSkills.isEmpty) return [];
    return _apiService.fetchCoursesForSkills(analysis.missingSkills);
  }

  void filterCourses({String? category, DifficultyLevel? difficulty}) {
    _filteredCourses = _allCourses.where((c) {
      final catMatch = category == null ||
          c.skillCategory.toLowerCase().contains(category.toLowerCase());
      final diffMatch =
          difficulty == null || c.difficultyLevel == difficulty;
      return catMatch && diffMatch;
    }).toList();
    notifyListeners();
  }

  void clearCourseFilter() {
    _filteredCourses = List.from(_allCourses);
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Skill Categorisation  (Technical / Soft / Other)
  // ─────────────────────────────────────────────────────────────────────────
  static const _techKw = {
    'flutter', 'dart', 'kotlin', 'swift', 'java', 'python',
    'javascript', 'typescript', 'react', 'node', 'firebase', 'mongodb',
    'sql', 'rest', 'graphql', 'docker', 'kubernetes', 'aws', 'azure',
    'gcp', 'git', 'android', 'ios', 'mvvm', 'mvc', 'hive', 'sqlite',
    'room', 'coroutines', 'redux', 'figma', 'tensorflow', 'ml', 'ai',
    'devops', 'ci/cd', 'jenkins', 'terraform', 'linux', 'bash', 'api',
    'sdk', 'oop', 'data structures', 'swiftui', 'xcode',
  };

  static const _softKw = {
    'communication', 'teamwork', 'leadership', 'problem solving',
    'critical thinking', 'time management', 'adaptability', 'creativity',
    'collaboration', 'project management', 'agile', 'scrum',
    'presentation', 'negotiation', 'mentoring', 'analytical', 'planning',
  };

  Map<String, List<String>> categoriseSkills(List<String> skills) {
    final result = <String, List<String>>{
      'Technical': [],
      'Soft': [],
      'Other': [],
    };
    for (final skill in skills) {
      final lower = skill.toLowerCase();
      if (_techKw.any((kw) => lower.contains(kw))) {
        result['Technical']!.add(skill);
      } else if (_softKw.any((kw) => lower.contains(kw))) {
        result['Soft']!.add(skill);
      } else {
        result['Other']!.add(skill);
      }
    }
    return result;
  }

  void analyseJobSkills(Job job) {
    _categorisedJobSkills = categoriseSkills(job.requiredSkills);
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // User Skills management
  // ─────────────────────────────────────────────────────────────────────────
  void addUserSkill(Skill skill) {
    if (!_userSkills.any((s) => s.id == skill.id)) {
      _userSkills.add(skill);
      notifyListeners();
    }
  }

  void removeUserSkill(String skillId) {
    _userSkills.removeWhere((s) => s.id == skillId);
    notifyListeners();
  }

  void updateProficiency(String skillId, int level) {
    final i = _userSkills.indexWhere((s) => s.id == skillId);
    if (i != -1) {
      _userSkills[i].proficiencyLevel = level;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Gap Analysis
  // ─────────────────────────────────────────────────────────────────────────
  SkillGapAnalysis analyzeSkillGap(Job job) {
    final userNames = _userSkills.map((s) => s.name.toLowerCase()).toSet();
    final required = job.requiredSkills;
    final matched =
        required.where((s) => userNames.contains(s.toLowerCase())).toList();
    final missing =
        required.where((s) => !userNames.contains(s.toLowerCase())).toList();
    final pct = required.isEmpty
        ? 0.0
        : (matched.length / required.length) * 100;
    return SkillGapAnalysis(
      jobTitle: job.title,
      company: job.company,
      matchedSkills: matched,
      missingSkills: missing,
      matchPercentage: pct,
    );
  }

  List<SkillGapAnalysis> getTopJobMatches(List<Job> jobs) {
    final list = jobs.map(analyzeSkillGap).toList();
    list.sort((a, b) => b.matchPercentage.compareTo(a.matchPercentage));
    return list.take(5).toList();
  }

  List<String> getRecommendedSkillsToLearn(List<Job> jobs) {
    final freq = <String, int>{};
    final userNames = _userSkills.map((s) => s.name.toLowerCase()).toSet();
    for (final job in jobs) {
      for (final skill in job.requiredSkills) {
        if (!userNames.contains(skill.toLowerCase())) {
          freq[skill] = (freq[skill] ?? 0) + 1;
        }
      }
    }
    final sorted = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(8).map((e) => e.key).toList();
  }

  List<String> get courseCategories {
    final cats = _allCourses.map((c) => c.skillCategory).toSet().toList();
    cats.sort();
    return cats;
  }

  List<Skill> _getMockSkills() => [
        Skill(id: '1', name: 'Flutter', category: 'Mobile', demandScore: 85),
        Skill(id: '2', name: 'Dart', category: 'Mobile', demandScore: 80),
        Skill(id: '3', name: 'Kotlin', category: 'Mobile', demandScore: 70),
        Skill(id: '4', name: 'Swift', category: 'Mobile', demandScore: 65),
        Skill(id: '5', name: 'React Native', category: 'Mobile', demandScore: 75),
        Skill(id: '6', name: 'Android', category: 'Mobile', demandScore: 60),
        Skill(id: '7', name: 'iOS', category: 'Mobile', demandScore: 55),
        Skill(id: '8', name: 'REST', category: 'Backend', demandScore: 90),
        Skill(id: '9', name: 'Firebase', category: 'Backend', demandScore: 78),
        Skill(id: '10', name: 'Node.js', category: 'Backend', demandScore: 82),
        Skill(id: '11', name: 'MongoDB', category: 'Database', demandScore: 68),
        Skill(id: '12', name: 'Git', category: 'Tools', demandScore: 95),
        Skill(id: '13', name: 'Docker', category: 'DevOps', demandScore: 72),
        Skill(id: '14', name: 'AWS', category: 'Cloud', demandScore: 80),
        Skill(id: '15', name: 'Figma', category: 'Design', demandScore: 65),
        Skill(id: '16', name: 'TypeScript', category: 'Web', demandScore: 85),
        Skill(id: '17', name: 'Redux', category: 'Web', demandScore: 60),
        Skill(id: '18', name: 'Python', category: 'Data', demandScore: 78),
        Skill(id: '19', name: 'Kubernetes', category: 'DevOps', demandScore: 62),
        Skill(id: '20', name: 'MVVM', category: 'Architecture', demandScore: 70),
      ];
}

class SkillGapAnalysis {
  final String jobTitle;
  final String company;
  final List<String> matchedSkills;
  final List<String> missingSkills;
  final double matchPercentage;

  SkillGapAnalysis({
    required this.jobTitle,
    required this.company,
    required this.matchedSkills,
    required this.missingSkills,
    required this.matchPercentage,
  });
}
