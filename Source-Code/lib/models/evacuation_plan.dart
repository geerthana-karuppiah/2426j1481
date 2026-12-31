/// Immutable models for school evacuation procedures, assembly points,
/// and step-by-step emergency instructions.
class AssemblyPoint {
  const AssemblyPoint({
    required this.id,
    required this.name,
    required this.zoneLabel,
    required this.landmark,
    required this.exitRoutes,
    required this.capacityHint,
    this.isPrimary = false,
    this.isIndoorShelter = false,
  });

  final String id;
  final String name;
  final String zoneLabel;
  final String landmark;
  final List<String> exitRoutes;
  final String capacityHint;
  final bool isPrimary;
  final bool isIndoorShelter;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'zoneLabel': zoneLabel,
        'landmark': landmark,
        'exitRoutes': exitRoutes,
        'capacityHint': capacityHint,
        'isPrimary': isPrimary,
        'isIndoorShelter': isIndoorShelter,
      };

  factory AssemblyPoint.fromJson(Map<String, dynamic> json) {
    return AssemblyPoint(
      id: json['id'] as String,
      name: json['name'] as String,
      zoneLabel: json['zoneLabel'] as String,
      landmark: json['landmark'] as String,
      exitRoutes: (json['exitRoutes'] as List<dynamic>).cast<String>(),
      capacityHint: json['capacityHint'] as String,
      isPrimary: json['isPrimary'] as bool? ?? false,
      isIndoorShelter: json['isIndoorShelter'] as bool? ?? false,
    );
  }
}

/// Single numbered step inside an [EvacuationPlan].
class EvacuationStep {
  const EvacuationStep({
    required this.stepNumber,
    required this.title,
    required this.instruction,
    this.safetyTip,
  });

  final int stepNumber;
  final String title;
  final String instruction;
  final String? safetyTip;

  Map<String, dynamic> toJson() => {
        'stepNumber': stepNumber,
        'title': title,
        'instruction': instruction,
        'safetyTip': safetyTip,
      };

  factory EvacuationStep.fromJson(Map<String, dynamic> json) {
    return EvacuationStep(
      stepNumber: json['stepNumber'] as int,
      title: json['title'] as String,
      instruction: json['instruction'] as String,
      safetyTip: json['safetyTip'] as String?,
    );
  }
}

/// Emergency procedure type used to style each [EvacuationPlan].
enum EvacuationScenario { fire, earthquake, weather, lockdown }

/// Complete offline school evacuation plan with ordered steps and reminders.
class EvacuationPlan {
  const EvacuationPlan({
    required this.id,
    required this.scenario,
    required this.title,
    required this.shortLabel,
    required this.summary,
    required this.destinationHint,
    required this.steps,
    required this.keyReminders,
  });

  final String id;
  final EvacuationScenario scenario;
  final String title;
  final String shortLabel;
  final String summary;
  final String destinationHint;
  final List<EvacuationStep> steps;
  final List<String> keyReminders;

  Map<String, dynamic> toJson() => {
        'id': id,
        'scenario': scenario.name,
        'title': title,
        'shortLabel': shortLabel,
        'summary': summary,
        'destinationHint': destinationHint,
        'steps': steps.map((s) => s.toJson()).toList(growable: false),
        'keyReminders': keyReminders,
      };

  factory EvacuationPlan.fromJson(Map<String, dynamic> json) {
    final scenarioName = json['scenario'] as String;
    return EvacuationPlan(
      id: json['id'] as String,
      scenario: EvacuationScenario.values.firstWhere(
        (value) => value.name == scenarioName,
        orElse: () => EvacuationScenario.fire,
      ),
      title: json['title'] as String,
      shortLabel: json['shortLabel'] as String,
      summary: json['summary'] as String,
      destinationHint: json['destinationHint'] as String,
      steps: (json['steps'] as List<dynamic>)
          .map((e) => EvacuationStep.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      keyReminders: (json['keyReminders'] as List<dynamic>).cast<String>(),
    );
  }
}
