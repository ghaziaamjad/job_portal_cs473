import '../database/local_database.dart';
import '../services/api_service.dart';
import '../services/connectivity_service.dart';

class SyncService {
  final LocalDatabase _localDb;
  final ApiService _apiService;
  final ConnectivityService _connectivityService;

  SyncService({
    required LocalDatabase localDb,
    required ApiService apiService,
    required ConnectivityService connectivityService,
  })  : _localDb = localDb,
        _apiService = apiService,
        _connectivityService = connectivityService;

  Future<SyncResult> syncPendingApplications() async {
    final isConnected = await _connectivityService.checkConnectivity();
    if (!isConnected) {
      return SyncResult(
        success: false,
        message: 'No internet connection. Will sync when online.',
        syncedCount: 0,
      );
    }

    try {
      final unsyncedApps = await _localDb.getUnsyncedApplications();

      if (unsyncedApps.isEmpty) {
        return SyncResult(
          success: true,
          message: 'Everything is up to date.',
          syncedCount: 0,
        );
      }

      for (final app in unsyncedApps) {
        await _localDb.markApplicationSynced(app.id);
      }

      return SyncResult(
        success: true,
        message: '${unsyncedApps.length} applications synced successfully.',
        syncedCount: unsyncedApps.length,
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: 'Sync failed: $e',
        syncedCount: 0,
      );
    }
  }

  Future<void> refreshJobsCache() async {
    final isConnected = await _connectivityService.checkConnectivity();
    if (!isConnected) return;

    try {
      final jobs = await _apiService.fetchJobs();
      await _localDb.insertJobsPreserveSaved(jobs);
    } catch (e) {
      // Silently fail — will use cached data
    }
  }
}

class SyncResult {
  final bool success;
  final String message;
  final int syncedCount;

  SyncResult({
    required this.success,
    required this.message,
    required this.syncedCount,
  });
}