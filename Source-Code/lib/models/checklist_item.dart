/// Grouping categories for school emergency readiness checklist items.
enum ChecklistCategory {
  beforeEmergency('Preparation'),
  evacuationKit('Emergency Kit'),
  duringDrill('During Event'),
  postEvent('After All-Clear');

  const ChecklistCategory(this.label);

  final String label;
}

/// Immutable checklist item tracked during safety inspections and drills.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.isCompleted = false,
    this.isCritical = false,
  });

  final String id;
  final String title;
  final String description;
  final ChecklistCategory category;
  final bool isCompleted;
  final bool isCritical;

  ChecklistItem copyWith({
    String? id,
    String? title,
    String? description,
    ChecklistCategory? category,
    bool? isCompleted,
    bool? isCritical,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      isCritical: isCritical ?? this.isCritical,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'isCompleted': isCompleted,
        'isCritical': isCritical,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String;
    return ChecklistItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: ChecklistCategory.values.firstWhere(
        (value) => value.name == categoryName,
        orElse: () => ChecklistCategory.beforeEmergency,
      ),
      isCompleted: json['isCompleted'] as bool? ?? false,
      isCritical: json['isCritical'] as bool? ?? false,
    );
  }
}
