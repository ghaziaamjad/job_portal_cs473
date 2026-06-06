import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/job_model.dart';
import '../models/application_model.dart';
import '../models/course_model.dart';

class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._internal();
  factory LocalDatabase() => _instance;
  LocalDatabase._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'job_portal_v2.db');
    return await openDatabase(path, version: 2, onCreate: _createTables,
        onUpgrade: (db, oldV, newV) async {
      if (oldV < 2) {
        await db.execute(
            'ALTER TABLE jobs ADD COLUMN isSaved INTEGER NOT NULL DEFAULT 0');
        // Add courses table if upgrading
        await db.execute('''
          CREATE TABLE IF NOT EXISTS courses (
            id TEXT PRIMARY KEY,
            skillName TEXT NOT NULL,
            skillCategory TEXT NOT NULL,
            recommendedCourse TEXT NOT NULL,
            courseProvider TEXT NOT NULL,
            duration TEXT NOT NULL,
            difficultyLevel TEXT NOT NULL,
            courseUrl TEXT
          )
        ''');
      }
    });
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE jobs (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        company TEXT NOT NULL,
        location TEXT NOT NULL,
        description TEXT NOT NULL,
        requiredSkills TEXT NOT NULL,
        salaryRange TEXT NOT NULL,
        jobType TEXT NOT NULL,
        experienceLevel TEXT NOT NULL,
        postedDate TEXT NOT NULL,
        category TEXT NOT NULL,
        isSaved INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE applications (
        id TEXT PRIMARY KEY,
        jobId TEXT NOT NULL,
        jobTitle TEXT NOT NULL,
        company TEXT NOT NULL,
        appliedDate TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'applied',
        notes TEXT,
        lastUpdated TEXT,
        interviewDate TEXT,
        isSynced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE user_skills (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        proficiencyLevel INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE search_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        query TEXT NOT NULL,
        searchDate TEXT NOT NULL
      )
    ''');

    // ── Courses cache (API 2) ──────────────────────────────────────────────
    await db.execute('''
      CREATE TABLE courses (
        id TEXT PRIMARY KEY,
        skillName TEXT NOT NULL,
        skillCategory TEXT NOT NULL,
        recommendedCourse TEXT NOT NULL,
        courseProvider TEXT NOT NULL,
        duration TEXT NOT NULL,
        difficultyLevel TEXT NOT NULL,
        courseUrl TEXT
      )
    ''');
  }

  // ══════════════════════════════════════════════════════════════════════════
  // JOBS
  // ══════════════════════════════════════════════════════════════════════════

  /// Returns the set of job IDs currently marked as saved in SQLite.
  /// Used by loadJobs() to preserve saved state across API refreshes.
  Future<Set<String>> getSavedJobIds() async {
    final db = await database;
    final maps =
        await db.query('jobs', columns: ['id'], where: 'isSaved = ?', whereArgs: [1]);
    return maps.map((m) => m['id'] as String).toSet();
  }

  /// Inserts new jobs but NEVER overwrites isSaved for existing records.
  /// This is the fix for the offline/favorites bug.
  Future<void> insertJobsPreserveSaved(List<Job> jobs) async {
    final db = await database;
    final batch = db.batch();
    for (final job in jobs) {
      // INSERT OR IGNORE means existing rows (with their isSaved) stay intact
      batch.rawInsert('''
        INSERT OR IGNORE INTO jobs
          (id, title, company, location, description, requiredSkills,
           salaryRange, jobType, experienceLevel, postedDate, category, isSaved)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
        job.id,
        job.title,
        job.company,
        job.location,
        job.description,
        job.requiredSkills.join(','),
        job.salaryRange,
        job.jobType,
        job.experienceLevel,
        job.postedDate.toIso8601String(),
        job.category,
        job.isSaved ? 1 : 0,
      ]);
      // Update metadata fields for existing rows but preserve isSaved
      batch.rawUpdate('''
        UPDATE jobs SET
          title = ?, company = ?, location = ?, description = ?,
          requiredSkills = ?, salaryRange = ?, jobType = ?,
          experienceLevel = ?, postedDate = ?, category = ?
        WHERE id = ?
      ''', [
        job.title,
        job.company,
        job.location,
        job.description,
        job.requiredSkills.join(','),
        job.salaryRange,
        job.jobType,
        job.experienceLevel,
        job.postedDate.toIso8601String(),
        job.category,
        job.id,
      ]);
    }
    await batch.commit(noResult: true);
  }

  Future<void> insertJob(Job job) async {
    final db = await database;
    await db.insert('jobs', _jobToMap(job),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Job>> getAllJobs() async {
    final db = await database;
    final maps = await db.query('jobs', orderBy: 'postedDate DESC');
    return maps.map(_jobFromMap).toList();
  }

  Future<List<Job>> getSavedJobs() async {
    final db = await database;
    final maps =
        await db.query('jobs', where: 'isSaved = ?', whereArgs: [1]);
    return maps.map(_jobFromMap).toList();
  }

  Future<List<Job>> searchJobs(String query) async {
    final db = await database;
    final maps = await db.query(
      'jobs',
      where: 'title LIKE ? OR company LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return maps.map(_jobFromMap).toList();
  }

  Future<List<Job>> filterJobs({
    String? jobType,
    String? experienceLevel,
    String? category,
    String? location,
  }) async {
    final db = await database;
    String w = '1=1';
    List<dynamic> args = [];
    if (jobType != null) {
      w += ' AND jobType = ?';
      args.add(jobType);
    }
    if (experienceLevel != null) {
      w += ' AND experienceLevel = ?';
      args.add(experienceLevel);
    }
    if (category != null) {
      w += ' AND category = ?';
      args.add(category);
    }
    if (location != null) {
      w += ' AND location LIKE ?';
      args.add('%$location%');
    }
    final maps = await db.query('jobs', where: w, whereArgs: args);
    return maps.map(_jobFromMap).toList();
  }

  /// Toggle save – this is what makes favorites persist offline.
  Future<void> toggleSaveJob(String jobId, bool isSaved) async {
    final db = await database;
    await db.update(
      'jobs',
      {'isSaved': isSaved ? 1 : 0},
      where: 'id = ?',
      whereArgs: [jobId],
    );
  }

  Map<String, dynamic> _jobToMap(Job job) => {
        'id': job.id,
        'title': job.title,
        'company': job.company,
        'location': job.location,
        'description': job.description,
        'requiredSkills': job.requiredSkills.join(','),
        'salaryRange': job.salaryRange,
        'jobType': job.jobType,
        'experienceLevel': job.experienceLevel,
        'postedDate': job.postedDate.toIso8601String(),
        'category': job.category,
        'isSaved': job.isSaved ? 1 : 0,
      };

  Job _jobFromMap(Map<String, dynamic> map) => Job(
        id: map['id'],
        title: map['title'],
        company: map['company'],
        location: map['location'],
        description: map['description'],
        requiredSkills: (map['requiredSkills'] as String).split(','),
        salaryRange: map['salaryRange'],
        jobType: map['jobType'],
        experienceLevel: map['experienceLevel'],
        postedDate: DateTime.parse(map['postedDate']),
        category: map['category'],
        isSaved: map['isSaved'] == 1,
      );

  // ══════════════════════════════════════════════════════════════════════════
  // APPLICATIONS
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> insertApplication(JobApplication app) async {
    final db = await database;
    await db.insert('applications', _appToMap(app),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<JobApplication>> getAllApplications() async {
    final db = await database;
    final maps =
        await db.query('applications', orderBy: 'appliedDate DESC');
    return maps.map(_applicationFromMap).toList();
  }

  Future<void> updateApplicationStatus(
      String id, ApplicationStatus status) async {
    final db = await database;
    await db.update(
      'applications',
      {
        'status': status.name,
        'lastUpdated': DateTime.now().toIso8601String(),
        'isSynced': 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteApplication(String id) async {
    final db = await database;
    await db.delete('applications', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<JobApplication>> getUnsyncedApplications() async {
    final db = await database;
    final maps = await db
        .query('applications', where: 'isSynced = ?', whereArgs: [0]);
    return maps.map(_applicationFromMap).toList();
  }

  Future<void> markApplicationSynced(String id) async {
    final db = await database;
    await db.update('applications', {'isSynced': 1},
        where: 'id = ?', whereArgs: [id]);
  }

  Map<String, dynamic> _appToMap(JobApplication a) => {
        'id': a.id,
        'jobId': a.jobId,
        'jobTitle': a.jobTitle,
        'company': a.company,
        'appliedDate': a.appliedDate.toIso8601String(),
        'status': a.status.name,
        'notes': a.notes,
        'lastUpdated': a.lastUpdated?.toIso8601String(),
        'interviewDate': a.interviewDate,
        'isSynced': a.isSynced ? 1 : 0,
      };

  JobApplication _applicationFromMap(Map<String, dynamic> m) => JobApplication(
        id: m['id'],
        jobId: m['jobId'],
        jobTitle: m['jobTitle'],
        company: m['company'],
        appliedDate: DateTime.parse(m['appliedDate']),
        status: ApplicationStatus.values.firstWhere(
          (e) => e.name == m['status'],
          orElse: () => ApplicationStatus.applied,
        ),
        notes: m['notes'],
        lastUpdated:
            m['lastUpdated'] != null ? DateTime.parse(m['lastUpdated']) : null,
        interviewDate: m['interviewDate'],
        isSynced: m['isSynced'] == 1,
      );

  // ══════════════════════════════════════════════════════════════════════════
  // COURSES CACHE  (API 2 offline storage)
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> insertCourses(List<CourseRecommendation> courses) async {
    final db = await database;
    final batch = db.batch();
    for (final c in courses) {
      batch.insert(
        'courses',
        {
          'id': c.id,
          'skillName': c.skillName,
          'skillCategory': c.skillCategory,
          'recommendedCourse': c.recommendedCourse,
          'courseProvider': c.courseProvider,
          'duration': c.duration,
          'difficultyLevel': c.difficultyLevel.name,
          'courseUrl': c.courseUrl,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<CourseRecommendation>> getAllCourses() async {
    final db = await database;
    final maps = await db.query('courses');
    return maps.map(_courseFromMap).toList();
  }

  CourseRecommendation _courseFromMap(Map<String, dynamic> m) =>
      CourseRecommendation(
        id: m['id'],
        skillName: m['skillName'],
        skillCategory: m['skillCategory'],
        recommendedCourse: m['recommendedCourse'],
        courseProvider: m['courseProvider'],
        duration: m['duration'],
        difficultyLevel: DifficultyLevel.values.firstWhere(
          (e) => e.name == m['difficultyLevel'],
          orElse: () => DifficultyLevel.beginner,
        ),
        courseUrl: m['courseUrl'],
      );

  // ══════════════════════════════════════════════════════════════════════════
  // SEARCH HISTORY
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> addSearchHistory(String query) async {
    final db = await database;
    await db.insert('search_history', {
      'query': query,
      'searchDate': DateTime.now().toIso8601String(),
    });
  }

  Future<List<String>> getSearchHistory() async {
    final db = await database;
    final maps = await db.query('search_history',
        orderBy: 'searchDate DESC', limit: 10);
    return maps.map((m) => m['query'] as String).toList();
  }

  Future<void> clearSearchHistory() async {
    final db = await database;
    await db.delete('search_history');
  }

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }
}
