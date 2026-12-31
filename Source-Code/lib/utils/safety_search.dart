import '../models/campus_status.dart';
import '../models/evacuation_plan.dart';
import '../models/safety_guide.dart';
import '../models/safety_lesson.dart';
import '../models/search_result.dart';

/// Pure, unit-testable search and category filtering helpers for
/// emergency guides, emergency types, and safety information.
abstract final class SafetySearch {
  static String _normalize(String value) => value.trim().toLowerCase();

  /// Deep search across guide title, summary, category, Do/Don't steps, and notes.
  static List<SafetyGuide> filterGuides(
    List<SafetyGuide> guides, {
    String query = '',
    GuideCategory? category,
  }) {
    final q = _normalize(query);
    return guides.where((guide) {
      if (category != null && guide.category != category) return false;
      if (q.isEmpty) return true;
      return _matchesQuery(q, [
        guide.title,
        guide.summary,
        guide.category.label,
        guide.emergencyNote,
        ...guide.doSteps,
        ...guide.dontSteps,
      ]);
    }).toList(growable: false);
  }

  /// Deep search across evacuation plan titles, destinations, steps, and reminders.
  static List<EvacuationPlan> filterEvacuationPlans(
    List<EvacuationPlan> plans, {
    String query = '',
    EvacuationScenario? scenario,
  }) {
    final q = _normalize(query);
    return plans.where((plan) {
      if (scenario != null && plan.scenario != scenario) return false;
      if (q.isEmpty) return true;
      return _matchesQuery(q, [
        plan.title,
        plan.shortLabel,
        plan.summary,
        plan.destinationHint,
        ...plan.keyReminders,
        ...plan.steps.expand((s) => [s.title, s.instruction, s.safetyTip ?? '']),
      ]);
    }).toList(growable: false);
  }

  /// Deep search across safety education lessons, audience tags, steps, and tips.
  static List<SafetyLesson> filterLessons(
    List<SafetyLesson> lessons, {
    String query = '',
    LessonCategory? category,
  }) {
    final q = _normalize(query);
    return lessons.where((lesson) {
      if (category != null && lesson.category != category) return false;
      if (q.isEmpty) return true;
      return _matchesQuery(q, [
        lesson.title,
        lesson.summary,
        lesson.category.label,
        lesson.audience,
        lesson.quickTip,
        ...lesson.steps,
      ]);
    }).toList(growable: false);
  }

  /// Builds a unified searchable index from all SchoolSafe safety sources.
  static List<SafetySearchItem> buildIndex({
    required List<SafetyGuide> guides,
    required List<EvacuationPlan> plans,
    required List<SafetyLesson> lessons,
    required List<SafetyNotice> notices,
  }) {
    return [
      for (final guide in guides)
        SafetySearchItem(
          id: guide.id,
          domain: SearchDomain.guides,
          title: guide.title,
          summary: guide.summary,
          categoryLabel: guide.category.label,
          keywords: [
            guide.title,
            guide.summary,
            guide.category.label,
            guide.emergencyNote,
            ...guide.doSteps,
            ...guide.dontSteps,
          ].join(' ').toLowerCase(),
          guide: guide,
        ),
      for (final plan in plans)
        SafetySearchItem(
          id: plan.id,
          domain: SearchDomain.emergencyTypes,
          title: plan.title,
          summary: plan.summary,
          categoryLabel: plan.shortLabel,
          keywords: [
            plan.title,
            plan.shortLabel,
            plan.summary,
            plan.destinationHint,
            ...plan.keyReminders,
            ...plan.steps.expand((s) => [s.title, s.instruction]),
          ].join(' ').toLowerCase(),
          plan: plan,
        ),
      for (final notice in notices)
        SafetySearchItem(
          id: notice.id,
          domain: SearchDomain.safetyInfo,
          title: notice.title,
          summary: notice.description,
          categoryLabel: notice.badgeLabel,
          keywords: [
            notice.title,
            notice.description,
            notice.badgeLabel,
          ].join(' ').toLowerCase(),
          notice: notice,
        ),
      for (final lesson in lessons)
        SafetySearchItem(
          id: lesson.id,
          domain: SearchDomain.safetyInfo,
          title: lesson.title,
          summary: lesson.summary,
          categoryLabel: lesson.category.label,
          keywords: [
            lesson.title,
            lesson.summary,
            lesson.category.label,
            lesson.audience,
            lesson.quickTip,
            ...lesson.steps,
          ].join(' ').toLowerCase(),
          lesson: lesson,
        ),
    ];
  }

  /// Filters unified [SafetySearchItem] entries by search query, domain, and category tag.
  static List<SafetySearchItem> searchIndex(
    List<SafetySearchItem> index, {
    String query = '',
    SearchDomain? domain,
    String? categoryFilter,
  }) {
    final q = _normalize(query);
    final c = categoryFilter == null ? '' : _normalize(categoryFilter);
    return index.where((item) {
      if (domain != null && item.domain != domain) return false;
      if (c.isNotEmpty &&
          !item.categoryLabel.toLowerCase().contains(c) &&
          !item.keywords.contains(c)) {
        return false;
      }
      if (q.isEmpty) return true;
      final tokens = q.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
      return tokens.every(item.keywords.contains);
    }).toList(growable: false);
  }

  static bool _matchesQuery(String normalizedQuery, List<String> fields) {
    final tokens =
        normalizedQuery.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    final haystack = fields.join(' ').toLowerCase();
    return tokens.every(haystack.contains);
  }
}
