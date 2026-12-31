import '../models/safety_guide.dart';
import 'checklist_service.dart';
import 'contact_service.dart';
import 'education_service.dart';
import 'evacuation_service.dart';
import 'floor_map_service.dart';
import 'guide_service.dart';

/// Snapshot of offline data availability for essential SchoolSafe modules.
class OfflineReadinessReport {
  const OfflineReadinessReport({
    required this.guideCount,
    required this.missingGuideCategories,
    required this.evacuationPlanCount,
    required this.assemblyPointCount,
    required this.checklistTaskCount,
    required this.contactCount,
    required this.lessonCount,
    required this.floorPlanCount,
  });

  final int guideCount;
  final List<GuideCategory> missingGuideCategories;
  final int evacuationPlanCount;
  final int assemblyPointCount;
  final int checklistTaskCount;
  final int contactCount;
  final int lessonCount;
  final int floorPlanCount;

  bool get guidesReady => guideCount >= 6 && missingGuideCategories.isEmpty;
  bool get evacuationReady =>
      evacuationPlanCount >= 4 && assemblyPointCount >= 2;
  bool get checklistReady => checklistTaskCount >= 8;
  bool get contactsReady => contactCount >= 5;
  bool get isFullyReady =>
      guidesReady && evacuationReady && checklistReady && contactsReady;
}

/// Checks bundled essential resources completely offline (zero network access).
class OfflineReadinessService {
  const OfflineReadinessService({
    this.guideService = const GuideService(),
    this.evacuationService = const EvacuationService(),
    this.checklistService = const ChecklistService(),
    this.contactService = const ContactService(),
    this.educationService = const EducationService(),
    this.floorMapService = const FloorMapService(),
  });

  final GuideService guideService;
  final EvacuationService evacuationService;
  final ChecklistService checklistService;
  final ContactService contactService;
  final EducationService educationService;
  final FloorMapService floorMapService;

  static const List<GuideCategory> essentialCategories = [
    GuideCategory.fire,
    GuideCategory.earthquake,
    GuideCategory.flood,
    GuideCategory.weather,
    GuideCategory.medical,
    GuideCategory.security,
  ];

  OfflineReadinessReport inspect() {
    final guides = guideService.getGuides();
    final presentCategories = guides.map((g) => g.category).toSet();
    final missing = essentialCategories
        .where((category) => !presentCategories.contains(category))
        .toList(growable: false);

    return OfflineReadinessReport(
      guideCount: guides.length,
      missingGuideCategories: missing,
      evacuationPlanCount: evacuationService.getEvacuationPlans().length,
      assemblyPointCount: evacuationService.getAssemblyPoints().length,
      checklistTaskCount: checklistService.getDefaultItems().length,
      contactCount: contactService.getSampleContacts().length,
      lessonCount: educationService.getLessons().length,
      floorPlanCount: floorMapService.getSampleFloorPlans().length,
    );
  }
}
