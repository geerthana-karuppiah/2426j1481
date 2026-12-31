import '../core/storage_keys.dart';
import '../models/checklist_item.dart';
import 'repositories.dart';
import 'storage_service.dart';

/// Provides default school emergency checklist tasks and offline completion persistence.
class ChecklistService implements ChecklistRepository {
  const ChecklistService({this.storage});

  final StorageService? storage;

  List<ChecklistItem> getDefaultItems() {
    return const [
      ChecklistItem(
        id: 'prep_exit_signs',
        title: 'Verify exit routes are unobstructed',
        description:
            'Ensure classroom doors, corridors, and stairwell exits have zero bags or furniture blocking them.',
        category: ChecklistCategory.beforeEmergency,
        isCritical: true,
      ),
      ChecklistItem(
        id: 'prep_roster',
        title: 'Keep class attendance roster updated',
        description:
            'Confirm the printed daily roster and student contact sheet are placed near the classroom exit.',
        category: ChecklistCategory.beforeEmergency,
        isCritical: true,
      ),
      ChecklistItem(
        id: 'prep_extinguisher',
        title: 'Check fire extinguisher gauge & access',
        description:
            'Confirm the nearest hallway extinguisher is visible, mounted securely, and in the green zone.',
        category: ChecklistCategory.beforeEmergency,
      ),
      ChecklistItem(
        id: 'kit_first_aid',
        title: 'Inspect first-aid kit supplies',
        description:
            'Check bandages, antiseptic wipes, sterile gauze, and gloves are stocked and within expiry date.',
        category: ChecklistCategory.evacuationKit,
        isCritical: true,
      ),
      ChecklistItem(
        id: 'kit_flashlight',
        title: 'Test flashlight & spare batteries',
        description:
            'Ensure emergency lighting works reliably for low-visibility evacuations or power outages.',
        category: ChecklistCategory.evacuationKit,
      ),
      ChecklistItem(
        id: 'kit_water_whistle',
        title: 'Pack whistle & bottled drinking water',
        description:
            'Keep an audible whistle for group signaling and clean drinking water in the go-bag.',
        category: ChecklistCategory.evacuationKit,
      ),
      ChecklistItem(
        id: 'drill_alarm',
        title: 'Respond immediately to alarm signal',
        description:
            'Pause activities, calm students, and direct everyone to leave personal belongings behind.',
        category: ChecklistCategory.duringDrill,
        isCritical: true,
      ),
      ChecklistItem(
        id: 'drill_stairs',
        title: 'Move via marked stairwells only',
        description:
            'Escort classes in single file down the nearest safe stairwell — never use elevators.',
        category: ChecklistCategory.duringDrill,
        isCritical: true,
      ),
      ChecklistItem(
        id: 'drill_assembly',
        title: 'Gather at designated assembly zone',
        description:
            'Line up by class at North Playground (or South Field if the primary exit is blocked).',
        category: ChecklistCategory.duringDrill,
      ),
      ChecklistItem(
        id: 'post_headcount',
        title: 'Complete full attendance headcount',
        description:
            'Verify every student and visitor is accounted for and report status to the safety coordinator.',
        category: ChecklistCategory.postEvent,
        isCritical: true,
      ),
      ChecklistItem(
        id: 'post_medical_check',
        title: 'Check for injuries or distress',
        description:
            'Escort anyone needing first aid or calm support to the medical team right away.',
        category: ChecklistCategory.postEvent,
      ),
      ChecklistItem(
        id: 'post_all_clear',
        title: 'Wait for official All-Clear signal',
        description:
            'Re-enter buildings only after administration or emergency responders declare it safe.',
        category: ChecklistCategory.postEvent,
      ),
    ];
  }

  @override
  Future<List<ChecklistItem>> loadItems() async {
    final defaults = getDefaultItems();
    final activeStorage = storage ?? await _tryCreateStorage();
    if (activeStorage == null) return defaults;

    final completedIds =
        (await activeStorage.readStringList(StorageKeys.checklistCompletedIds))
            .toSet();
    return defaults
        .map((item) => item.copyWith(isCompleted: completedIds.contains(item.id)))
        .toList(growable: false);
  }

  @override
  Future<void> saveCompletedIds(Set<String> completedIds) async {
    final activeStorage = storage ?? await _tryCreateStorage();
    if (activeStorage == null) return;
    await activeStorage.writeStringList(
      StorageKeys.checklistCompletedIds,
      completedIds.toList(growable: false),
    );
  }

  @override
  Future<void> resetAll() => saveCompletedIds(<String>{});

  Future<StorageService?> _tryCreateStorage() async {
    try {
      return await StorageService.create();
    } catch (_) {
      return null;
    }
  }
}
