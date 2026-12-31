import '../core/storage_keys.dart';
import '../models/mock_drill.dart';
import 'repositories.dart';
import 'storage_service.dart';

/// Provides offline mock evacuation drill scenarios and persists completion
/// summaries locally using [StorageService].
class DrillService implements DrillRepository {
  const DrillService({this.storage});

  final StorageService? storage;

  @override
  List<MockDrillScenario> getScenarios() {
    return const [
      MockDrillScenario(
        id: 'drill_fire',
        type: DrillType.fire,
        title: 'Fire Evacuation Mock Drill',
        shortLabel: 'Fire Drill',
        briefing:
            'Simulate a classroom smoke/fire alarm evacuation from start to assembly headcount. This is a timed practice exercise only.',
        assemblyZone: 'North Playground (Main Gate)',
        targetSeconds: 180,
        instructions: [
          'Announce clearly that a scheduled mock fire drill is beginning.',
          'Stop classroom activities and instruct participants to leave bags behind.',
          'Lead the group in a calm single-file line using the nearest marked stairwell.',
          'Assemble at North Playground, finish the headcount, and record elapsed time.',
          'Complete the participation checklist and review missed items before returning.',
        ],
        participationChecklist: [
          DrillTask(
            id: 'fire_alarm_ack',
            title: 'Drill signal announced clearly',
            detail: 'All students and staff paused activity immediately on cue.',
          ),
          DrillTask(
            id: 'fire_roster',
            title: 'Attendance roster collected',
            detail: 'Group leader carried the daily printed class sheet.',
          ),
          DrillTask(
            id: 'fire_sweep',
            title: 'Room & restroom check completed',
            detail: 'Confirmed nobody remained inside desks, labs, or washrooms.',
          ),
          DrillTask(
            id: 'fire_stairs',
            title: 'Calm single-file stairwell exit',
            detail: 'Walked without running and avoided all elevators.',
          ),
          DrillTask(
            id: 'fire_headcount',
            title: 'Assembly headcount verified',
            detail: 'Every participant accounted for at North Playground.',
          ),
          DrillTask(
            id: 'fire_all_clear',
            title: 'All-clear briefing delivered',
            detail: 'Reviewed drill timing and feedback before re-entering.',
            isRequired: false,
          ),
        ],
      ),
      MockDrillScenario(
        id: 'drill_earthquake',
        type: DrillType.earthquake,
        title: 'Earthquake Drop & Evacuate Drill',
        shortLabel: 'Earthquake',
        briefing:
            'Practice the Drop, Cover, and Hold On response followed by a calm exit to open ground after shaking stops.',
        assemblyZone: 'North Playground (Open Field)',
        targetSeconds: 210,
        instructions: [
          'Call "Earthquake Drill — Drop, Cover, and Hold On" to begin.',
          'Hold protective cover beneath sturdy desks away from windows for 45 seconds.',
          'Signal "Shaking Stopped" and inspect doorway clearance before moving.',
          'Escort participants downstairs away from trees, glass, and power lines.',
          'Verify headcount outdoors and log observations in the summary.',
        ],
        participationChecklist: [
          DrillTask(
            id: 'eq_drop_cover',
            title: 'Drop, Cover & Hold On performed',
            detail: 'Participants protected heads and necks under sturdy desks.',
          ),
          DrillTask(
            id: 'eq_windows',
            title: 'Kept clear of glass & shelves',
            detail: 'Moved away from windows and unsecured overhead objects.',
          ),
          DrillTask(
            id: 'eq_hold_wait',
            title: 'Waited until shaking-stopped cue',
            detail: 'Nobody ran toward exits during the active shaking phase.',
          ),
          DrillTask(
            id: 'eq_hazard_scan',
            title: 'Checked hallway for simulated hazards',
            detail: 'Looked for blocked stairs or debris before stepping out.',
          ),
          DrillTask(
            id: 'eq_open_ground',
            title: 'Assembled safely in open ground',
            detail: 'Remained clear of outer walls and completed attendance.',
          ),
        ],
      ),
      MockDrillScenario(
        id: 'drill_weather',
        type: DrillType.weather,
        title: 'Severe Weather Shelter Drill',
        shortLabel: 'Weather Shelter',
        briefing:
            'Rehearse moving classes from upper rooms and outdoor fields into the interior Block C shelter space.',
        assemblyZone: 'Main Auditorium (Block C, Ground Floor)',
        targetSeconds: 240,
        instructions: [
          'Announce a practice severe weather advisory over the room channel.',
          'Close windows and blinds, and secure loose outdoor items if safe.',
          'Escort participants calmly along interior corridors into Main Auditorium.',
          'Check flashlights and first-aid pouch availability at the shelter desk.',
          'Complete attendance count inside and confirm dismissal readiness.',
        ],
        participationChecklist: [
          DrillTask(
            id: 'wx_advisory',
            title: 'Weather warning acknowledged',
            detail: 'Classes stopped outdoor/window-side tasks immediately.',
          ),
          DrillTask(
            id: 'wx_windows',
            title: 'Windows & doors secured',
            detail: 'Closed openings and turned off non-essential equipment.',
          ),
          DrillTask(
            id: 'wx_interior_move',
            title: 'Moved safely to indoor shelter',
            detail: 'Followed interior hallways to Ground Floor Main Auditorium.',
          ),
          DrillTask(
            id: 'wx_supplies',
            title: 'Emergency supplies verified',
            detail: 'Confirmed flashlight, water, and first-aid kit at desk.',
            isRequired: false,
          ),
          DrillTask(
            id: 'wx_headcount',
            title: 'Indoor headcount verified',
            detail: 'All participants checked in by class group.',
          ),
        ],
      ),
    ];
  }

  @override
  Future<List<DrillCompletionSummary>> loadHistory() async {
    final activeStorage = storage ?? await _tryCreateStorage();
    if (activeStorage == null) return const [];
    try {
      final rawList = await activeStorage.readJsonList(StorageKeys.drillHistory);
      return rawList
          .map(DrillCompletionSummary.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<DrillCompletionSummary>> saveSummary(
    DrillCompletionSummary summary,
  ) async {
    final existing = await loadHistory();
    final updated = [summary, ...existing].take(12).toList(growable: false);
    final activeStorage = storage ?? await _tryCreateStorage();
    if (activeStorage != null) {
      await activeStorage.writeJsonList(
        StorageKeys.drillHistory,
        updated.map((e) => e.toJson()).toList(growable: false),
      );
    }
    return updated;
  }

  Future<StorageService?> _tryCreateStorage() async {
    try {
      return await StorageService.create();
    } catch (_) {
      return null;
    }
  }
}
