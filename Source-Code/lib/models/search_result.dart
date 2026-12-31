import 'campus_status.dart';
import 'evacuation_plan.dart';
import 'safety_guide.dart';
import 'safety_lesson.dart';

/// High-level content domains covered by unified SchoolSafe search.
enum SearchDomain {
  guides('Emergency Guides'),
  emergencyTypes('Emergency Types'),
  safetyInfo('Safety Info');

  const SearchDomain(this.label);

  final String label;
}

/// Normalized search entry unifying emergency guides, evacuation scenarios,
/// safety notices, and educational safety lessons.
class SafetySearchItem {
  const SafetySearchItem({
    required this.id,
    required this.domain,
    required this.title,
    required this.summary,
    required this.categoryLabel,
    required this.keywords,
    this.guide,
    this.plan,
    this.lesson,
    this.notice,
  });

  final String id;
  final SearchDomain domain;
  final String title;
  final String summary;
  final String categoryLabel;
  final String keywords;
  final SafetyGuide? guide;
  final EvacuationPlan? plan;
  final SafetyLesson? lesson;
  final SafetyNotice? notice;
}
