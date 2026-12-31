import '../models/models.dart';

/// Backend-agnostic repository contracts for SchoolSafe data access.
///
/// Current implementations serve offline bundled/local data via
/// `SharedPreferences`. Future REST, GraphQL, or Firebase integrations can
/// implement these interfaces without changing any UI screens.
abstract interface class CampusStatusRepository {
  Future<CampusStatus> fetchStatus();
  Future<List<SafetyNotice>> fetchSafetyNotices();
}

abstract interface class EvacuationRepository {
  Future<List<AssemblyPoint>> fetchAssemblyPoints();
  Future<List<EvacuationPlan>> fetchEvacuationPlans();
}

abstract interface class GuideRepository {
  Future<List<SafetyGuide>> fetchGuides();
}

abstract interface class EducationRepository {
  Future<List<SafetyLesson>> fetchLessons();
}

abstract interface class ContactRepository {
  Future<List<EmergencyContact>> fetchContacts();
}

abstract interface class FloorMapRepository {
  Future<List<SchoolFloorPlan>> fetchFloorPlans();
}

abstract interface class ChecklistRepository {
  Future<List<ChecklistItem>> loadItems();
  Future<void> saveCompletedIds(Set<String> completedIds);
  Future<void> resetAll();
}

abstract interface class DrillRepository {
  List<MockDrillScenario> getScenarios();
  Future<List<DrillCompletionSummary>> loadHistory();
  Future<List<DrillCompletionSummary>> saveSummary(
    DrillCompletionSummary summary,
  );
}

abstract interface class PreferencesRepository {
  Future<UserPreferences> load();
  Future<void> save(UserPreferences preferences);
  Future<UserPreferences> reset();
}
