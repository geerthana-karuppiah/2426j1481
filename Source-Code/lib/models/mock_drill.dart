/// Type of simulated school evacuation drill.
enum DrillType {
  fire('Fire'),
  earthquake('Earthquake'),
  weather('Severe Weather');

  const DrillType(this.label);

  final String label;
}

/// Single actionable item inside a mock drill participation checklist.
class DrillTask {
  const DrillTask({
    required this.id,
    required this.title,
    required this.detail,
    this.isRequired = true,
  });

  final String id;
  final String title;
  final String detail;
  final bool isRequired;
}

/// Complete offline template for running a practice evacuation drill.
class MockDrillScenario {
  const MockDrillScenario({
    required this.id,
    required this.type,
    required this.title,
    required this.shortLabel,
    required this.briefing,
    required this.assemblyZone,
    required this.targetSeconds,
    required this.instructions,
    required this.participationChecklist,
  });

  final String id;
  final DrillType type;
  final String title;
  final String shortLabel;
  final String briefing;
  final String assemblyZone;
  final int targetSeconds;
  final List<String> instructions;
  final List<DrillTask> participationChecklist;
}

/// Saved record produced when a mock evacuation drill finishes.
class DrillCompletionSummary {
  const DrillCompletionSummary({
    required this.id,
    required this.scenarioId,
    required this.scenarioTitle,
    required this.completedAtIso,
    required this.elapsedSeconds,
    required this.targetSeconds,
    required this.participantCount,
    required this.completedTasks,
    required this.totalTasks,
    required this.missedTaskTitles,
    this.notes = '',
  });

  final String id;
  final String scenarioId;
  final String scenarioTitle;
  final String completedAtIso;
  final int elapsedSeconds;
  final int targetSeconds;
  final int participantCount;
  final int completedTasks;
  final int totalTasks;
  final List<String> missedTaskTitles;
  final String notes;

  bool get metTargetTime => elapsedSeconds <= targetSeconds;

  int get completionPercent =>
      totalTasks == 0 ? 0 : ((completedTasks / totalTasks) * 100).round();

  Map<String, dynamic> toJson() => {
        'id': id,
        'scenarioId': scenarioId,
        'scenarioTitle': scenarioTitle,
        'completedAtIso': completedAtIso,
        'elapsedSeconds': elapsedSeconds,
        'targetSeconds': targetSeconds,
        'participantCount': participantCount,
        'completedTasks': completedTasks,
        'totalTasks': totalTasks,
        'missedTaskTitles': missedTaskTitles,
        'notes': notes,
      };

  factory DrillCompletionSummary.fromJson(Map<String, dynamic> json) {
    return DrillCompletionSummary(
      id: json['id'] as String,
      scenarioId: json['scenarioId'] as String,
      scenarioTitle: json['scenarioTitle'] as String,
      completedAtIso: json['completedAtIso'] as String,
      elapsedSeconds: json['elapsedSeconds'] as int,
      targetSeconds: json['targetSeconds'] as int,
      participantCount: json['participantCount'] as int,
      completedTasks: json['completedTasks'] as int,
      totalTasks: json['totalTasks'] as int,
      missedTaskTitles:
          (json['missedTaskTitles'] as List<dynamic>? ?? const []).cast<String>(),
      notes: json['notes'] as String? ?? '',
    );
  }
}
