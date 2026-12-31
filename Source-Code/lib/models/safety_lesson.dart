/// Categories for preventive safety education lessons.
enum LessonCategory {
  preparedness('Preparedness'),
  firstAid('First Aid'),
  commute('Commute'),
  digital('Digital'),
  personal('Personal'),
  campus('Campus');

  const LessonCategory(this.label);

  final String label;
}

/// Visual illustration style displayed at the top of each [SafetyLesson] card.
enum LessonIllustrationType {
  backpack,
  exitSign,
  firstAid,
  bus,
  lock,
  buddy,
  hydration,
  alert,
}

/// Immutable bite-sized safety lesson with simple step-by-step instructions.
class SafetyLesson {
  const SafetyLesson({
    required this.id,
    required this.category,
    required this.illustration,
    required this.title,
    required this.summary,
    required this.audience,
    required this.durationMinutes,
    required this.steps,
    required this.quickTip,
  });

  final String id;
  final LessonCategory category;
  final LessonIllustrationType illustration;
  final String title;
  final String summary;
  final String audience;
  final int durationMinutes;
  final List<String> steps;
  final String quickTip;

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.name,
        'illustration': illustration.name,
        'title': title,
        'summary': summary,
        'audience': audience,
        'durationMinutes': durationMinutes,
        'steps': steps,
        'quickTip': quickTip,
      };

  factory SafetyLesson.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String;
    final illustrationName = json['illustration'] as String;
    return SafetyLesson(
      id: json['id'] as String,
      category: LessonCategory.values.firstWhere(
        (value) => value.name == categoryName,
        orElse: () => LessonCategory.preparedness,
      ),
      illustration: LessonIllustrationType.values.firstWhere(
        (value) => value.name == illustrationName,
        orElse: () => LessonIllustrationType.alert,
      ),
      title: json['title'] as String,
      summary: json['summary'] as String,
      audience: json['audience'] as String,
      durationMinutes: json['durationMinutes'] as int? ?? 3,
      steps: (json['steps'] as List<dynamic>).cast<String>(),
      quickTip: json['quickTip'] as String,
    );
  }
}
