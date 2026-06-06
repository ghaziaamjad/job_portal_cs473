import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/application_model.dart';
import '../models/job_model.dart';
import '../database/local_database.dart';
import '../services/sync_service.dart';

class ApplicationProvider extends ChangeNotifier {
  final LocalDatabase _localDb;
  final SyncService _syncService;

  ApplicationProvider({
    required LocalDatabase localDb,
    required SyncService syncService,
  })  : _localDb = localDb,
        _syncService = syncService;

  List<JobApplication> _applications = [];
  bool _isLoading = false;
  String? _syncMessage;

  List<JobApplication> get applications => _applications;
  bool get isLoading => _isLoading;
  String? get syncMessage => _syncMessage;

  int get totalApplications => _applications.length;
  int get activeApplications => _applications
      .where((a) =>
          a.status != ApplicationStatus.rejected &&
          a.status != ApplicationStatus.withdrawn)
      .length;
  int get interviewCount =>
      _applications.where((a) => a.status == ApplicationStatus.interview).length;
  int get offerCount =>
      _applications.where((a) => a.status == ApplicationStatus.offer).length;

  Future<void> loadApplications() async {
    _isLoading = true;
    notifyListeners();

    _applications = await _localDb.getAllApplications();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> applyForJob(Job job, {String? notes}) async {
    final alreadyApplied = _applications.any((a) => a.jobId == job.id);
    if (alreadyApplied) return false;

    final application = JobApplication(
      id: const Uuid().v4(),
      jobId: job.id,
      jobTitle: job.title,
      company: job.company,
      appliedDate: DateTime.now(),
      lastUpdated: DateTime.now(),
      notes: notes,
      isSynced: false,
    );

    await _localDb.insertApplication(application);
    _applications.insert(0, application);
    notifyListeners();

    _syncInBackground();

    return true;
  }

  Future<void> updateStatus(String id, ApplicationStatus status) async {
    await _localDb.updateApplicationStatus(id, status);
    final index = _applications.indexWhere((a) => a.id == id);
    if (index != -1) {
      _applications[index].status = status;
      _applications[index].lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  Future<void> deleteApplication(String id) async {
    await _localDb.deleteApplication(id);
    _applications.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  Future<void> syncApplications() async {
    final result = await _syncService.syncPendingApplications();
    _syncMessage = result.message;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 3));
    _syncMessage = null;
    notifyListeners();
  }

  void _syncInBackground() {
    _syncService.syncPendingApplications().then((_) {});
  }

  bool hasApplied(String jobId) {
    return _applications.any((a) => a.jobId == jobId);
  }

  Map<String, int> get applicationsByStatus {
    final map = <String, int>{};
    for (final app in _applications) {
      final key = app.statusText;
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }

  List<JobApplication> getApplicationsByStatus(ApplicationStatus status) {
    return _applications.where((a) => a.status == status).toList();
  }
}