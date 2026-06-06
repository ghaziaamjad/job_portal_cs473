import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/job_model.dart';
import '../models/application_model.dart';
import '../models/course_model.dart';

class ApiService {
  static const Duration _timeout = Duration(seconds: 30);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };


  Future<List<Job>> fetchJobs({
    int offset = 0,
    int limit = 20,
    String? query,
    String? employmentType,
    String? seniority,
  }) async {
    try {
      final params = <String, String>{
        'offset': offset.toString(),
        'limit': limit.toString(),
        if (query != null && query.isNotEmpty) 'q': query,
        if (employmentType != null) 'employment_type': employmentType,
        if (seniority != null) 'seniority': seniority,
      };

      // Use search endpoint when query/filters exist, browse endpoint otherwise
      final endpoint = (query != null && query.isNotEmpty)
          ? 'https://himalayas.app/jobs/api/search'
          : 'https://himalayas.app/jobs/api';

      final uri = Uri.parse(endpoint).replace(queryParameters: params);
      final response =
          await http.get(uri, headers: _headers).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Himalayas returns { "jobs": [...], "total": N }
        final List jobsList = data['jobs'] ?? [];
        return jobsList
            .map((j) => _jobFromHimalayas(j as Map<String, dynamic>))
            .toList();
      } else {
        return _getMockJobs();
      }
    } catch (_) {
      // Network unavailable – caller will use SQLite cache
      return [];
    }
  }

  /// Maps a Himalayas API job object → our Job model
  Job _jobFromHimalayas(Map<String, dynamic> j) {
    // salary: { min, max, currency }
    String salary = 'Not disclosed';
    final salaryMap = j['salary'];
    if (salaryMap != null) {
      final min = salaryMap['min'];
      final max = salaryMap['max'];
      final cur = salaryMap['currency'] ?? 'USD';
      if (min != null && max != null) {
        salary = '$cur ${_fmt(min)} – ${_fmt(max)} / yr';
      } else if (min != null) {
        salary = '$cur ${_fmt(min)}+ / yr';
      }
    }

    // locationRestrictions: [] means worldwide
    final locs = (j['locationRestrictions'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    final location = locs.isEmpty ? 'Worldwide (Remote)' : locs.join(', ');

    // categories list → use first as category
    final cats = (j['categories'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    final category = cats.isNotEmpty ? cats.first : 'General';

    // Extract skills keywords from description (simple heuristic)
    final desc = j['description'] ?? '';
    final skills = _extractSkillsFromText(desc.toString());

    return Job(
      id: j['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: j['title'] ?? 'Untitled',
      company: (j['company'] as Map<String, dynamic>?)?['name'] ?? 'Unknown',
      location: location,
      description: _stripHtml(desc.toString()),
      requiredSkills: skills,
      salaryRange: salary,
      jobType: (j['employmentType'] ?? 'Full Time').toString(),
      experienceLevel: (j['seniority'] ?? 'mid').toString().toLowerCase(),
      postedDate: j['createdAt'] != null
          ? DateTime.tryParse(j['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      category: category,
    );
  }

  String _fmt(dynamic num) {
    if (num == null) return '0';
    final n = (num is int) ? num : (num as double).toInt();
    if (n >= 1000) return '\$${(n / 1000).toStringAsFixed(0)}k';
    return n.toString();
  }

  String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  List<String> _extractSkillsFromText(String text) {
    const keywords = [
      'Flutter', 'Dart', 'React', 'React Native', 'Vue', 'Angular',
      'Node.js', 'Python', 'Java', 'Kotlin', 'Swift', 'TypeScript',
      'JavaScript', 'Go', 'Rust', 'PHP', 'Ruby', 'C++', 'C#',
      'AWS', 'GCP', 'Azure', 'Docker', 'Kubernetes', 'Firebase',
      'MongoDB', 'PostgreSQL', 'MySQL', 'Redis', 'GraphQL', 'REST',
      'Git', 'CI/CD', 'Figma', 'Agile', 'Scrum', 'TDD',
    ];
    final lower = text.toLowerCase();
    return keywords
        .where((k) => lower.contains(k.toLowerCase()))
        .take(8)
        .toList();
  }

  // ══════════════════════════════════════════════════════════════════════════
  // API 2 – Coursera Catalog API  (Skills & Training)
  // Base URL : https://api.coursera.org/api/courses.v1
  // No API key required. Public beta catalog API.
  // Docs     : https://build.coursera.org/app-platform/catalog/
  //
  // Fields returned:
  //   name            → Skill Name (course title maps to skill)
  //   domainTypes     → Skill Category  (e.g. "computer-science")
  //   description     → Recommended Course/Training
  //   level           → Difficulty Level (beginner / intermediate / advanced)
  // ══════════════════════════════════════════════════════════════════════════

  Future<List<CourseRecommendation>> fetchCourseRecommendations({
    String? skillQuery,
    String? category,
    DifficultyLevel? difficulty,
    int limit = 50,
  }) async {
    try {
      // Coursera Catalog API – fetch courses with required fields
      final params = <String, String>{
        'fields': 'name,description,domainTypes,level',
        'limit': limit.toString(),
        if (skillQuery != null && skillQuery.isNotEmpty) 'q': 'search',
        if (skillQuery != null && skillQuery.isNotEmpty) 'query': skillQuery,
      };

      final uri = Uri.parse('https://api.coursera.org/api/courses.v1')
          .replace(queryParameters: params);

      final response =
          await http.get(uri, headers: _headers).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List elements = data['elements'] ?? [];
        final courses = elements
            .map((e) => _courseFromCoursera(e as Map<String, dynamic>))
            .toList();

        // Apply local filters
        return courses.where((c) {
          final catOk = category == null ||
              c.skillCategory.toLowerCase().contains(category.toLowerCase());
          final diffOk = difficulty == null || c.difficultyLevel == difficulty;
          return catOk && diffOk;
        }).toList();
      } else {
        return _getMockCourses(
            skillQuery: skillQuery,
            category: category,
            difficulty: difficulty);
      }
    } catch (_) {
      return _getMockCourses(
          skillQuery: skillQuery,
          category: category,
          difficulty: difficulty);
    }
  }

  Future<List<CourseRecommendation>> fetchCoursesForSkills(
      List<String> skills) async {
    if (skills.isEmpty) return [];
    // Fetch for first missing skill to keep API calls minimal
    return fetchCourseRecommendations(skillQuery: skills.first, limit: 30);
  }

  /// Maps a Coursera catalog element → our CourseRecommendation model
  CourseRecommendation _courseFromCoursera(Map<String, dynamic> e) {
    // domainTypes: [{ domainId: "computer-science", subdomainId: "mobile-development" }]
    final domains = (e['domainTypes'] as List?) ?? [];
    String category = 'Technology';
    String skillName = 'General';
    if (domains.isNotEmpty) {
      final d = domains.first as Map<String, dynamic>;
      category = _prettifyDomain(d['domainId']?.toString() ?? 'technology');
      skillName = _prettifyDomain(
          d['subdomainId']?.toString() ?? d['domainId']?.toString() ?? 'skill');
    }

    // level field
    final lvl = (e['level'] ?? '').toString().toLowerCase();
    DifficultyLevel diff;
    if (lvl.contains('adv') || lvl.contains('expert')) {
      diff = DifficultyLevel.advanced;
    } else if (lvl.contains('inter') || lvl.contains('mixed')) {
      diff = DifficultyLevel.intermediate;
    } else {
      diff = DifficultyLevel.beginner;
    }

    final name = (e['name'] ?? 'Unnamed Course').toString();
    final desc = (e['description'] ?? '').toString();
    // Use course description as recommended course/training detail
    final courseDetail = desc.length > 100 ? '${desc.substring(0, 97)}…' : desc;

    return CourseRecommendation(
      id: e['id']?.toString() ?? name.hashCode.toString(),
      skillName: skillName,
      skillCategory: category,
      recommendedCourse: name,
      courseProvider: 'Coursera',
      duration: 'Self-paced',
      difficultyLevel: diff,
      courseUrl: 'https://www.coursera.org/learn/${_slugify(name)}',
    );
  }

  String _prettifyDomain(String id) {
    return id
        .split('-')
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  String _slugify(String name) {
    return name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
  }

  // ══════════════════════════════════════════════════════════════════════════
  // FALLBACK MOCK DATA  (used when device is offline)
  // ══════════════════════════════════════════════════════════════════════════

  List<Job> _getMockJobs() => [
        Job(
          id: 'm1',
          title: 'Flutter Developer',
          company: 'TechCorp Pakistan',
          location: 'Karachi, Pakistan',
          description:
              'We are looking for an experienced Flutter developer to join our mobile team. You will develop and maintain high-quality mobile applications using Flutter and Dart.',
          requiredSkills: ['Flutter', 'Dart', 'REST', 'Firebase', 'Git'],
          salaryRange: 'PKR 80,000 – 120,000',
          jobType: 'Full Time',
          experienceLevel: 'mid',
          postedDate: DateTime.now().subtract(const Duration(days: 2)),
          category: 'Mobile Development',
        ),
        Job(
          id: 'm2',
          title: 'Android Developer',
          company: 'Mobilink Digital',
          location: 'Lahore, Pakistan',
          description:
              'Join our Android team to build innovative mobile solutions for millions of users. Kotlin and MVVM architecture experience required.',
          requiredSkills: ['Kotlin', 'Android', 'MVVM', 'Git'],
          salaryRange: 'PKR 70,000 – 100,000',
          jobType: 'Full Time',
          experienceLevel: 'junior',
          postedDate: DateTime.now().subtract(const Duration(days: 5)),
          category: 'Mobile Development',
        ),
        Job(
          id: 'm3',
          title: 'React Native Developer',
          company: 'Arbisoft',
          location: 'Lahore, Pakistan',
          description:
              'Work on exciting cross-platform mobile projects using React Native for international clients.',
          requiredSkills: ['React Native', 'JavaScript', 'TypeScript', 'Redux'],
          salaryRange: 'PKR 90,000 – 140,000',
          jobType: 'Full Time',
          experienceLevel: 'mid',
          postedDate: DateTime.now().subtract(const Duration(days: 1)),
          category: 'Mobile Development',
        ),
        Job(
          id: 'm4',
          title: 'iOS Developer',
          company: 'Systems Limited',
          location: 'Islamabad, Pakistan',
          description:
              'Develop native iOS applications for enterprise clients using Swift and SwiftUI.',
          requiredSkills: ['Swift', 'SwiftUI', 'Xcode', 'REST'],
          salaryRange: 'PKR 100,000 – 150,000',
          jobType: 'Full Time',
          experienceLevel: 'senior',
          postedDate: DateTime.now().subtract(const Duration(days: 3)),
          category: 'Mobile Development',
        ),
        Job(
          id: 'm5',
          title: 'Full Stack Developer',
          company: 'Netsol Technologies',
          location: 'Lahore, Pakistan',
          description:
              'Build end-to-end solutions using Flutter, Node.js, and MongoDB.',
          requiredSkills: ['Flutter', 'Node.js', 'MongoDB', 'Docker', 'AWS'],
          salaryRange: 'PKR 120,000 – 180,000',
          jobType: 'Full Time',
          experienceLevel: 'senior',
          postedDate: DateTime.now().subtract(const Duration(days: 7)),
          category: 'Full Stack',
        ),
        Job(
          id: 'm6',
          title: 'DevOps Engineer',
          company: 'Teradata',
          location: 'Remote',
          description:
              'Manage CI/CD pipelines and cloud infrastructure for mobile app deployment.',
          requiredSkills: ['AWS', 'Docker', 'Kubernetes', 'CI/CD'],
          salaryRange: 'PKR 150,000 – 200,000',
          jobType: 'Full Time',
          experienceLevel: 'senior',
          postedDate: DateTime.now().subtract(const Duration(days: 10)),
          category: 'DevOps',
        ),
      ];

  /// Public accessor for offline fallback
  List<CourseRecommendation> getMockCourses() => _getMockCourses();

  List<CourseRecommendation> _getMockCourses({
    String? skillQuery,
    String? category,
    DifficultyLevel? difficulty,
  }) {
    final all = [
      CourseRecommendation(
        id: 'mc1',
        skillName: 'Flutter',
        skillCategory: 'Mobile Development',
        recommendedCourse: 'The Complete Flutter & Dart Bootcamp',
        courseProvider: 'Coursera / Udemy',
        duration: '28 hours',
        difficultyLevel: DifficultyLevel.beginner,
        courseUrl: 'https://www.coursera.org/learn/flutter-dart',
      ),
      CourseRecommendation(
        id: 'mc2',
        skillName: 'Dart',
        skillCategory: 'Mobile Development',
        recommendedCourse: 'Dart Programming Language Guide',
        courseProvider: 'Coursera',
        duration: '10 hours',
        difficultyLevel: DifficultyLevel.beginner,
        courseUrl: 'https://www.coursera.org/learn/dart-programming',
      ),
      CourseRecommendation(
        id: 'mc3',
        skillName: 'Kotlin',
        skillCategory: 'Mobile Development',
        recommendedCourse: 'Android Development with Kotlin',
        courseProvider: 'Coursera',
        duration: '32 hours',
        difficultyLevel: DifficultyLevel.intermediate,
        courseUrl: 'https://www.coursera.org/learn/kotlin-android',
      ),
      CourseRecommendation(
        id: 'mc4',
        skillName: 'Node.js',
        skillCategory: 'Backend Development',
        recommendedCourse: 'Server-side Development with NodeJS',
        courseProvider: 'Coursera – HKUST',
        duration: '20 hours',
        difficultyLevel: DifficultyLevel.intermediate,
        courseUrl:
            'https://www.coursera.org/learn/server-side-nodejs',
      ),
      CourseRecommendation(
        id: 'mc5',
        skillName: 'AWS',
        skillCategory: 'Cloud Computing',
        recommendedCourse: 'AWS Fundamentals Specialization',
        courseProvider: 'Coursera – AWS',
        duration: '30 hours',
        difficultyLevel: DifficultyLevel.beginner,
        courseUrl: 'https://www.coursera.org/specializations/aws-fundamentals',
      ),
      CourseRecommendation(
        id: 'mc6',
        skillName: 'Docker',
        skillCategory: 'DevOps',
        recommendedCourse: 'Docker Mastery – DevOps Bootcamp',
        courseProvider: 'Coursera',
        duration: '15 hours',
        difficultyLevel: DifficultyLevel.intermediate,
        courseUrl: 'https://www.coursera.org/learn/docker',
      ),
      CourseRecommendation(
        id: 'mc7',
        skillName: 'Python',
        skillCategory: 'Data Science',
        recommendedCourse: 'Python for Everybody Specialization',
        courseProvider: 'Coursera – Michigan',
        duration: '40 hours',
        difficultyLevel: DifficultyLevel.beginner,
        courseUrl: 'https://www.coursera.org/specializations/python',
      ),
      CourseRecommendation(
        id: 'mc8',
        skillName: 'TypeScript',
        skillCategory: 'Web Development',
        recommendedCourse: 'TypeScript: The Complete Course',
        courseProvider: 'Coursera',
        duration: '12 hours',
        difficultyLevel: DifficultyLevel.intermediate,
        courseUrl: 'https://www.coursera.org/learn/typescript',
      ),
      CourseRecommendation(
        id: 'mc9',
        skillName: 'Git',
        skillCategory: 'Developer Tools',
        recommendedCourse: 'Version Control with Git',
        courseProvider: 'Coursera – Atlassian',
        duration: '8 hours',
        difficultyLevel: DifficultyLevel.beginner,
        courseUrl: 'https://www.coursera.org/learn/version-control-with-git',
      ),
      CourseRecommendation(
        id: 'mc10',
        skillName: 'React',
        skillCategory: 'Web Development',
        recommendedCourse: 'Front-End Web Development with React',
        courseProvider: 'Coursera – HKUST',
        duration: '18 hours',
        difficultyLevel: DifficultyLevel.intermediate,
        courseUrl:
            'https://www.coursera.org/learn/front-end-react',
      ),
    ];

    return all.where((c) {
      final qOk = skillQuery == null ||
          c.skillName.toLowerCase().contains(skillQuery.toLowerCase()) ||
          c.recommendedCourse.toLowerCase().contains(skillQuery.toLowerCase());
      final catOk = category == null ||
          c.skillCategory.toLowerCase().contains(category.toLowerCase());
      final diffOk = difficulty == null || c.difficultyLevel == difficulty;
      return qOk && catOk && diffOk;
    }).toList();
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}
