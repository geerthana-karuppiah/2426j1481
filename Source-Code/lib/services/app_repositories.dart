import 'campus_status_service.dart';
import 'checklist_service.dart';
import 'contact_service.dart';
import 'drill_service.dart';
import 'education_service.dart';
import 'evacuation_service.dart';
import 'floor_map_service.dart';
import 'guide_service.dart';
import 'preferences_service.dart';
import 'repositories.dart';
import 'storage_service.dart';

/// Lightweight dependency container bundling all SchoolSafe data repositories.
///
/// Swap any repository implementation here (for example, replacing local
/// sample services with HTTP/Firebase clients) without modifying UI widgets.
class AppRepositories {
  const AppRepositories({
    required this.campusStatus,
    required this.evacuation,
    required this.guides,
    required this.education,
    required this.contacts,
    required this.floorMaps,
    required this.checklist,
    required this.drills,
    required this.preferences,
  });

  final CampusStatusRepository campusStatus;
  final EvacuationRepository evacuation;
  final GuideRepository guides;
  final EducationRepository education;
  final ContactRepository contacts;
  final FloorMapRepository floorMaps;
  final ChecklistRepository checklist;
  final DrillRepository drills;
  final PreferencesRepository preferences;

  /// Creates the default offline-first repository bundle backed by bundled
  /// sample data and local `SharedPreferences` storage.
  factory AppRepositories.offline({StorageService? storage}) {
    return AppRepositories(
      campusStatus: const CampusStatusService(),
      evacuation: const EvacuationService(),
      guides: const GuideService(),
      education: const EducationService(),
      contacts: const ContactService(),
      floorMaps: const FloorMapService(),
      checklist: ChecklistService(storage: storage),
      drills: DrillService(storage: storage),
      preferences: PreferencesService(storage: storage),
    );
  }
}
