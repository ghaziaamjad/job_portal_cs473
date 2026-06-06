import 'package:flutter/foundation.dart';
import '../models/job_model.dart';
import '../services/api_service.dart';
import '../database/local_database.dart';
import '../services/connectivity_service.dart';

enum JobLoadingState { idle, loading, loaded, error }

class JobProvider extends ChangeNotifier {
  final ApiService _apiService;
  final LocalDatabase _localDb;
  final ConnectivityService _connectivityService;

  JobProvider({
    required ApiService apiService,
    required LocalDatabase localDb,
    required ConnectivityService connectivityService,
  })  : _apiService = apiService,
        _localDb = localDb,
        _connectivityService = connectivityService;

  List<Job> _jobs = [];
  List<Job> _filteredJobs = [];
  List<Job> _savedJobs = [];
  JobLoadingState _state = JobLoadingState.idle;
  String _errorMessage = '';

  String _searchQuery = '';
  String? _selectedJobType;
  String? _selectedExperience;
  String? _selectedCategory;
  String? _selectedLocation;

  List<Job> get jobs =>
      (_filteredJobs.isEmpty && _searchQuery.isEmpty &&
              _selectedJobType == null &&
              _selectedCategory == null)
          ? _jobs
          : _filteredJobs;
  List<Job> get savedJobs => _savedJobs;
  JobLoadingState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == JobLoadingState.loading;
  String? get selectedJobType => _selectedJobType;
  String? get selectedExperience => _selectedExperience;
  String? get selectedCategory => _selectedCategory;

  List<String> get categories {
    final cats = _jobs.map((j) => j.category).toSet().toList();
    cats.sort();
    return cats;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LOAD JOBS – OFFLINE BUG FIX
  // Problem: Har baar API se naye jobs aate the aur isSaved = false ho jaata
  // Fix:     SQLite mein jo isSaved = 1 hain unhe preserve kiya jata hai.
  //          Naye API jobs insert karte waqt sirf woh naye records insert hote
  //          hain – purane saved records overwrite nahi hote.
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> loadJobs({bool forceRefresh = false}) async {
    _state = JobLoadingState.loading;
    notifyListeners();

    try {
      final isOnline = await _connectivityService.checkConnectivity();

      if (isOnline || forceRefresh) {
        // 1. API se fresh data fetch karo
        final apiJobs = await _apiService.fetchJobs();

        if (apiJobs.isNotEmpty) {
          // 2. SQLite se existing saved-job IDs nikalo
          final savedIds = await _localDb.getSavedJobIds();

          // 3. API response mein saved status merge karo
          final mergedJobs = apiJobs.map((job) {
            return savedIds.contains(job.id)
                ? job.copyWith(isSaved: true)
                : job;
          }).toList();

          // 4. SQLite mein save karo – ONLY NEW RECORDS
          //    (insertJobsPreserveSaved purane isSaved ko overwrite nahi karta)
          await _localDb.insertJobsPreserveSaved(mergedJobs);
          _jobs = await _localDb.getAllJobs();
        } else {
          // API ne kuch nahi diya → cache use karo
          _jobs = await _localDb.getAllJobs();
        }
      } else {
        // Offline → sirf local cache
        _jobs = await _localDb.getAllJobs();
      }

      _savedJobs = _jobs.where((j) => j.isSaved).toList();
      _filteredJobs = List.from(_jobs);
      _state = JobLoadingState.loaded;
    } catch (e) {
      try {
        _jobs = await _localDb.getAllJobs();
        _savedJobs = _jobs.where((j) => j.isSaved).toList();
        _filteredJobs = List.from(_jobs);
        _state = JobLoadingState.loaded;
      } catch (_) {
        _errorMessage = e.toString();
        _state = JobLoadingState.error;
      }
    }

    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SAVE / UNSAVE JOB  – persists to SQLite immediately
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> toggleSaveJob(String jobId) async {
    final index = _jobs.indexWhere((j) => j.id == jobId);
    if (index == -1) return;

    final job = _jobs[index];
    final newState = !job.isSaved;

    // Update in-memory list
    _jobs[index] = job.copyWith(isSaved: newState);

    // Persist to SQLite – this survives app restarts
    await _localDb.toggleSaveJob(jobId, newState);

    _savedJobs = _jobs.where((j) => j.isSaved).toList();
    _applyFilters();
  }

  Future<void> loadSavedJobs() async {
    _savedJobs = await _localDb.getSavedJobs();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Search & Filter
  // ─────────────────────────────────────────────────────────────────────────
  void searchJobs(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setFilter({
    String? jobType,
    String? experience,
    String? category,
    String? location,
  }) {
    _selectedJobType = jobType;
    _selectedExperience = experience;
    _selectedCategory = category;
    _selectedLocation = location;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedJobType = null;
    _selectedExperience = null;
    _selectedCategory = null;
    _selectedLocation = null;
    _filteredJobs = List.from(_jobs);
    notifyListeners();
  }

  void _applyFilters() {
    _filteredJobs = _jobs.where((job) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!job.title.toLowerCase().contains(q) &&
            !job.company.toLowerCase().contains(q) &&
            !job.location.toLowerCase().contains(q) &&
            !job.description.toLowerCase().contains(q) &&
            !job.requiredSkills.any((s) => s.toLowerCase().contains(q))) {
          return false;
        }
      }
      if (_selectedJobType != null && job.jobType != _selectedJobType) {
        return false;
      }
      if (_selectedExperience != null &&
          job.experienceLevel != _selectedExperience) return false;
      if (_selectedCategory != null && job.category != _selectedCategory) {
        return false;
      }
      if (_selectedLocation != null &&
          !job.location
              .toLowerCase()
              .contains(_selectedLocation!.toLowerCase())) return false;
      return true;
    }).toList();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Analytics
  // ─────────────────────────────────────────────────────────────────────────
  Map<String, int> get jobsByCategory {
    final map = <String, int>{};
    for (final job in _jobs) {
      map[job.category] = (map[job.category] ?? 0) + 1;
    }
    return map;
  }

  Map<String, int> get jobsByType {
    final map = <String, int>{};
    for (final job in _jobs) {
      map[job.jobType] = (map[job.jobType] ?? 0) + 1;
    }
    return map;
  }

  Map<String, int> get jobsByExperience {
    final map = <String, int>{};
    for (final job in _jobs) {
      map[job.experienceLevel] = (map[job.experienceLevel] ?? 0) + 1;
    }
    return map;
  }

  List<MapEntry<String, int>> get topSkillsDemand {
    final skillCount = <String, int>{};
    for (final job in _jobs) {
      for (final skill in job.requiredSkills) {
        skillCount[skill] = (skillCount[skill] ?? 0) + 1;
      }
    }
    final sorted = skillCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(10).toList();
  }
}
