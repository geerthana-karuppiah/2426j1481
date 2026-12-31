/// Categories of school emergencies covered by offline [SafetyGuide] entries.
enum GuideCategory {
  fire('Fire'),
  earthquake('Earthquake'),
  flood('Flood'),
  weather('Weather'),
  medical('Medical'),
  security('Security'),
  other('Other');

  const GuideCategory(this.label);

  final String label;
}

/// Immutable offline safety protocol with structured Do / Don't guidance.
class SafetyGuide {
  const SafetyGuide({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.doSteps,
    required this.dontSteps,
    required this.emergencyNote,
    this.readMinutes = 2,
  });

  final String id;
  final GuideCategory category;
  final String title;
  final String summary;
  final List<String> doSteps;
  final List<String> dontSteps;
  final String emergencyNote;
  final int readMinutes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.name,
        'title': title,
        'summary': summary,
        'doSteps': doSteps,
        'dontSteps': dontSteps,
        'emergencyNote': emergencyNote,
        'readMinutes': readMinutes,
      };

  factory SafetyGuide.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String;
    return SafetyGuide(
      id: json['id'] as String,
      category: GuideCategory.values.firstWhere(
        (value) => value.name == categoryName,
        orElse: () => GuideCategory.other,
      ),
      title: json['title'] as String,
      summary: json['summary'] as String,
      doSteps: (json['doSteps'] as List<dynamic>).cast<String>(),
      dontSteps: (json['dontSteps'] as List<dynamic>).cast<String>(),
      emergencyNote: json['emergencyNote'] as String,
      readMinutes: json['readMinutes'] as int? ?? 2,
    );
  }
}
