# Job Portal App - CS473 Mobile Application Development 2
## Exam Assignment Solution

---

## Project Structure

```
lib/
├── main.dart                          # App entry point + Provider setup
├── models/
│   ├── job_model.dart                 # Job data model (Hive + JSON)
│   ├── job_model.g.dart               # Generated adapters
│   ├── skill_model.dart               # Skill data model
│   ├── skill_model.g.dart             # Generated adapters
│   ├── application_model.dart         # JobApplication model
│   └── application_model.g.dart       # Generated adapters
├── services/
│   ├── api_service.dart               # REST API calls (HTTP)
│   ├── connectivity_service.dart      # Network monitoring
│   └── sync_service.dart              # Offline sync manager
├── database/
│   └── local_database.dart            # SQLite CRUD operations
├── providers/
│   ├── job_provider.dart              # Job state management
│   ├── application_provider.dart      # Application state
│   └── skill_provider.dart            # Skill + gap analysis
└── screens/
    ├── home_screen.dart               # Bottom nav + offline banner
    ├── job_list_screen.dart           # Job listing + search + save
    ├── job_detail_screen.dart         # Job details + skill match
    ├── application_tracking_screen.dart  # Application tracker
    ├── skill_analysis_screen.dart     # Skill gap analysis
    ├── analytics_dashboard_screen.dart   # Charts + analytics
    └── search_filter_screen.dart      # Filter jobs
```

---

## Features Implemented

### 1. REST API Integration (api_service.dart)
- Fetch jobs with pagination, search, filters
- Submit applications to server
- Sync offline applications
- Full error handling with `ApiException`
- Mock data for testing without real API

### 2. Local SQLite Database (local_database.dart)
- Tables: jobs, applications, user_skills, search_history
- Full CRUD for jobs and applications
- Batch insert for performance
- Complex filter queries
- Offline-first architecture

### 3. Provider State Management
- `JobProvider`: job list, search, filter, save, analytics
- `ApplicationProvider`: apply, track status, sync
- `SkillProvider`: skill gap analysis, recommendations

### 4. Hive Caching
- Job, Skill, Application models are Hive-annotated
- Fast local caching with TypeAdapters

### 5. Offline Support + Sync (sync_service.dart)
- ConnectivityService monitors network in real-time
- Offline banner shown when disconnected
- Applications saved locally when offline
- Auto-sync when connection restored

### 6. Job Search & Filtering (search_filter_screen.dart)
- Real-time search by title, company, skills
- Filter by: job type, experience, category, location
- Combined filter + search support

### 7. Skill Gap Analysis (skill_provider.dart)
- Users add their skills with proficiency level (1-5 stars)
- Match percentage calculated per job
- Missing skills highlighted
- Top job matches ranked
- Skills to learn recommended by demand

### 8. Application Tracking (application_tracking_screen.dart)
- Visual progress bar: Applied → Screening → Interview → Offer
- Status updates
- Sync indicator for offline apps
- Stats: total, active, interviews, offers

### 9. Analytics Dashboard (analytics_dashboard_screen.dart)
- Pie chart: jobs by category (fl_chart)
- Bar chart: jobs by employment type
- Application status breakdown
- Top skills in demand

---

## How to Run

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Build APK
flutter build apk --release
```

---

## Dependencies Used

| Package | Purpose |
|---------|---------|
| provider | State management |
| http | REST API calls |
| sqflite | Local SQLite database |
| hive + hive_flutter | Fast key-value caching |
| connectivity_plus | Network monitoring |
| fl_chart | Analytics charts |
| uuid | Generate unique IDs |
| intl | Date formatting |
| shimmer | Loading animations |

---

## Design Patterns Used

- **Repository Pattern**: Database layer separated from business logic
- **Provider Pattern**: Reactive state management
- **Offline-First**: Local DB as source of truth, API for sync
- **MVVM**: Screens observe providers (ViewModels)
