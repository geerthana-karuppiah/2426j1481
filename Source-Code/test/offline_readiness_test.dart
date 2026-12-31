import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/models/safety_guide.dart';
import 'package:rainwater_calculator/models/search_result.dart';
import 'package:rainwater_calculator/models/user_preferences.dart';
import 'package:rainwater_calculator/providers/app_state_controller.dart';
import 'package:rainwater_calculator/services/checklist_service.dart';
import 'package:rainwater_calculator/services/education_service.dart';
import 'package:rainwater_calculator/services/evacuation_service.dart';
import 'package:rainwater_calculator/services/guide_service.dart';
import 'package:rainwater_calculator/services/offline_readiness_service.dart';
import 'package:rainwater_calculator/services/preferences_service.dart';
import 'package:rainwater_calculator/services/storage_service.dart';
import 'package:rainwater_calculator/utils/safety_search.dart';

void main() {
  group('Offline Readiness Verification', () {
    test('Essential safety guides cover core emergencies without network', () {
      const service = GuideService();
      final guides = service.getGuides();
      final categories = guides.map((g) => g.category).toSet();

      expect(guides, isNotEmpty);
      expect(categories, contains(GuideCategory.fire));
      expect(categories, contains(GuideCategory.earthquake));
      expect(categories, contains(GuideCategory.flood));
      expect(categories, contains(GuideCategory.weather));
      expect(categories, contains(GuideCategory.medical));
      expect(categories, contains(GuideCategory.security));

      for (final guide in guides) {
        expect(guide.doSteps, isNotEmpty);
        expect(guide.dontSteps, isNotEmpty);
        expect(guide.emergencyNote, isNotEmpty);
      }
    });

    test('Evacuation plans and assembly points load offline', () {
      const service = EvacuationService();
      final points = service.getAssemblyPoints();
      final plans = service.getEvacuationPlans();

      expect(points.length, greaterThanOrEqualTo(2));
      expect(points.any((p) => p.isPrimary), isTrue);
      expect(plans.length, greaterThanOrEqualTo(4));

      for (final plan in plans) {
        expect(plan.steps, isNotEmpty);
        expect(plan.keyReminders, isNotEmpty);
      }
    });

    test('OfflineReadinessService reports all essential modules ready', () {
      const checker = OfflineReadinessService();
      final report = checker.inspect();

      expect(report.isFullyReady, isTrue);
      expect(report.missingGuideCategories, isEmpty);
      expect(report.checklistTaskCount, greaterThanOrEqualTo(8));
    });
  });

  group('Offline Persistence (Simulated Restart)', () {
    test('Checklist progress persists and resets locally', () async {
      final storage = StorageService.memory();
      final service1 = ChecklistService(storage: storage);

      final initial = await service1.loadItems();
      expect(initial.every((item) => !item.isCompleted), isTrue);

      final savedIds = {initial.first.id, initial.last.id};
      await service1.saveCompletedIds(savedIds);

      // Simulate restart with a fresh service instance sharing the same storage
      final service2 = ChecklistService(storage: storage);
      final reloaded = await service2.loadItems();
      final completedIds =
          reloaded.where((item) => item.isCompleted).map((i) => i.id).toSet();

      expect(completedIds, savedIds);

      await service2.resetAll();
      final afterReset = await service2.loadItems();
      expect(afterReset.any((item) => item.isCompleted), isFalse);
    });

    test('User preferences persist across simulated restart', () async {
      final storage = StorageService.memory();
      final service1 = PreferencesService(storage: storage);

      const updated = UserPreferences(
        role: UserRole.teacher,
        emergencyAlerts: true,
        drillReminders: false,
        checklistReminders: true,
        largeText: true,
        highContrast: true,
        reduceMotion: true,
      );
      await service1.save(updated);

      final service2 = PreferencesService(storage: storage);
      final loaded = await service2.load();

      expect(loaded.role, UserRole.teacher);
      expect(loaded.drillReminders, isFalse);
      expect(loaded.checklistReminders, isTrue);
      expect(loaded.largeText, isTrue);
      expect(loaded.highContrast, isTrue);
      expect(loaded.reduceMotion, isTrue);
    });

    test('AppStateController hydrates saved state offline', () async {
      final storage = StorageService.memory();
      final checklist = ChecklistService(storage: storage);
      final prefs = PreferencesService(storage: storage);

      await checklist.saveCompletedIds({'prep_exit_signs', 'prep_roster'});
      await prefs.save(const UserPreferences(role: UserRole.administrator));

      final controller = AppStateController(storage: storage);
      await controller.hydrate();
      await controller.toggleTheme();
      await controller.markOnboardingComplete();

      final restarted = AppStateController(storage: storage);
      await restarted.hydrate();

      expect(restarted.isReady, isTrue);
      expect(restarted.checklistCompleted, 2);
      expect(restarted.preferences.role, UserRole.administrator);
      expect(restarted.isDarkMode, isTrue);
      expect(restarted.onboardingComplete, isTrue);
    });
  });

  group('Offline Deep Search & Filtering', () {
    test('Searches guides by step text and category offline', () {
      const guideService = GuideService();
      final allGuides = guideService.getGuides();

      final floodResults = SafetySearch.filterGuides(
        allGuides,
        category: GuideCategory.flood,
      );
      expect(floodResults, isNotEmpty);
      expect(floodResults.every((g) => g.category == GuideCategory.flood), isTrue);

      final elevatorResults =
          SafetySearch.filterGuides(allGuides, query: 'elevators');
      expect(elevatorResults, isNotEmpty);
    });

    test('Unified search indexes guides, evacuation types, and lessons', () {
      final index = SafetySearch.buildIndex(
        guides: const GuideService().getGuides(),
        plans: const EvacuationService().getEvacuationPlans(),
        lessons: const EducationService().getLessons(),
        notices: const [],
      );

      final guideMatches = SafetySearch.searchIndex(
        index,
        query: 'fire',
        domain: SearchDomain.guides,
      );
      final typeMatches = SafetySearch.searchIndex(
        index,
        query: 'fire',
        domain: SearchDomain.emergencyTypes,
      );

      expect(guideMatches, isNotEmpty);
      expect(typeMatches, isNotEmpty);
    });
  });
}
