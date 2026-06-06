import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/job_model.dart';
import 'models/skill_model.dart';
import 'models/application_model.dart';
import 'models/course_model.dart';
import 'services/api_service.dart';
import 'services/connectivity_service.dart';
import 'services/sync_service.dart';
import 'database/local_database.dart';
import 'providers/job_provider.dart';
import 'providers/application_provider.dart';
import 'providers/skill_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hive init (used for Skill model caching)
  await Hive.initFlutter();
  Hive.registerAdapter(SkillAdapter());
  Hive.registerAdapter(JobApplicationAdapter());


  runApp(const JobPortalApp());
}

class JobPortalApp extends StatelessWidget {
  const JobPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localDb = LocalDatabase();
    final apiService = ApiService();
    final connectivityService = ConnectivityService();
    final syncService = SyncService(
      localDb: localDb,
      apiService: apiService,
      connectivityService: connectivityService,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => JobProvider(
            apiService: apiService,
            localDb: localDb,
            connectivityService: connectivityService,
          )..loadJobs(),
        ),
        ChangeNotifierProvider(
          create: (_) => ApplicationProvider(
            localDb: localDb,
            syncService: syncService,
          )..loadApplications(),
        ),
        // SkillProvider now receives both apiService + localDb
        // so it can cache Coursera courses to SQLite for offline use
        ChangeNotifierProvider(
          create: (_) => SkillProvider(
            apiService: apiService,
            localDb: localDb,
          )..initialize(),
        ),
        Provider<ConnectivityService>.value(value: connectivityService),
      ],
      child: MaterialApp(
        title: 'Smart Job Finder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E88E5),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Color(0xFF1E88E5),
            foregroundColor: Colors.white,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              padding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
