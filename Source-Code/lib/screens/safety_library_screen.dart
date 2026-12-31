import 'package:material_ui/material_ui.dart';

import '../models/safety_lesson.dart';
import '../services/education_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/safety/lesson_illustration.dart';

/// Searchable Safety Education Library featuring categories, clean vector-style
/// illustrations, and simple step-by-step instructions.
class SafetyLibraryScreen extends StatefulWidget {
  const SafetyLibraryScreen({
    super.key,
    this.service = const EducationService(),
  });

  final EducationService service;

  @override
  State<SafetyLibraryScreen> createState() => _SafetyLibraryScreenState();
}

class _SafetyLibraryScreenState extends State<SafetyLibraryScreen> {
  late final List<SafetyLesson> _allLessons;
  final TextEditingController _searchController = TextEditingController();
  LessonCategory? _selectedCategory;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _allLessons = widget.service.getLessons();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SafetyLesson> get _filteredLessons {
    final normalized = _query.trim().toLowerCase();
    return _allLessons.where((lesson) {
      final matchesCategory =
          _selectedCategory == null || lesson.category == _selectedCategory;
      final matchesQuery = normalized.isEmpty ||
          lesson.title.toLowerCase().contains(normalized) ||
          lesson.summary.toLowerCase().contains(normalized) ||
          lesson.category.label.toLowerCase().contains(normalized) ||
          lesson.audience.toLowerCase().contains(normalized);
      return matchesCategory && matchesQuery;
    }).toList(growable: false);
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _query = '';
      _searchController.clear();
    });
  }

  void _openLesson(SafetyLesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SafetyLessonDetailScreen(lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredLessons;
    final hasFilters = _selectedCategory != null || _query.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Safety Library')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppBreakpoints.maxContentWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Learn Everyday Safety',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Short illustrated guides with simple steps for students & staff',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(
                      label: '${_allLessons.length} Lessons',
                      tone: StatusBadgeTone.accent,
                      icon: AppIcons.guide,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Search bar
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search go-bag, bus, online safety, exits...',
                    prefixIcon: const Icon(AppIcons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(AppIcons.close),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Category chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      for (final category in LessonCategory.values) ...[
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (_) => setState(
                            () => _selectedCategory =
                                _selectedCategory == category ? null : category,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                SectionHeader(
                  title: _selectedCategory == null
                      ? 'All Lessons'
                      : '${_selectedCategory!.label} Lessons',
                  subtitle: '${filtered.length} illustrated guide'
                      '${filtered.length == 1 ? '' : 's'}',
                  actionLabel: hasFilters ? 'Reset' : null,
                  onAction: hasFilters ? _clearFilters : null,
                ),
                const SizedBox(height: AppSpacing.md),

                if (filtered.isEmpty)
                  EmptyState(
                    icon: AppIcons.search,
                    title: 'No matching lessons',
                    message:
                        'Try a simpler keyword or reset the category filter to browse all lessons.',
                    actionLabel: 'Show All Lessons',
                    onAction: _clearFilters,
                  )
                else
                  ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 3,
                    tabletBreakpoint: 660,
                    desktopBreakpoint: 960,
                    children: filtered
                        .map(
                          (lesson) => _LessonCard(
                            lesson: lesson,
                            onTap: () => _openLesson(lesson),
                          ),
                        )
                        .toList(growable: false),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.onTap,
  });

  final SafetyLesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LessonIllustration(
            type: lesson.illustration,
            height: 112,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
          ),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label: lesson.category.label,
                      tone: StatusBadgeTone.info,
                    ),
                    const Spacer(),
                    Text(
                      '${lesson.durationMinutes} min',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  lesson.title,
                  style: textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  lesson.summary,
                  style: textTheme.bodySmall,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.people_outline_rounded,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        lesson.audience,
                        style: textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      AppIcons.chevronRight,
                      size: AppIconSize.sm,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Focused detail view with illustration header, numbered steps, and quick tip.
class SafetyLessonDetailScreen extends StatelessWidget {
  const SafetyLessonDetailScreen({
    super.key,
    required this.lesson,
  });

  final SafetyLesson lesson;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(lesson.category.label)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppBreakpoints.maxFocusedWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LessonIllustration(
                  type: lesson.illustration,
                  height: 176,
                  borderRadius: AppRadius.cardLarge,
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    StatusBadge(
                      label: lesson.category.label,
                      tone: StatusBadgeTone.info,
                    ),
                    StatusBadge(
                      label: lesson.audience,
                      tone: StatusBadgeTone.neutral,
                    ),
                    StatusBadge(
                      label: '${lesson.durationMinutes} min read',
                      tone: StatusBadgeTone.safe,
                      icon: AppIcons.clock,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(lesson.title, style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(lesson.summary, style: textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.xxl),
                const SectionHeader(
                  title: 'Simple Instructions',
                  subtitle: 'Easy steps to remember and practice',
                ),
                const SizedBox(height: AppSpacing.md),
                for (var i = 0; i < lesson.steps.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.navy,
                            borderRadius: AppRadius.input,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            lesson.steps[i],
                            style: textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl),
                AppCard(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
                  borderColor: AppColors.safetyOrange.withValues(alpha: 0.4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppColors.safetyOrange,
                        size: AppIconSize.md,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Remember This Tip',
                              style: textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              lesson.quickTip,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
