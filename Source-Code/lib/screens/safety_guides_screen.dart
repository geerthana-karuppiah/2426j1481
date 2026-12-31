import 'package:material_ui/material_ui.dart';

import '../models/safety_guide.dart';
import '../services/guide_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';

/// Searchable, filterable offline Safety Guides covering fire, earthquake,
/// flood, severe weather, medical, security, and other school emergencies.
class SafetyGuidesScreen extends StatefulWidget {
  const SafetyGuidesScreen({
    super.key,
    this.service = const GuideService(),
  });

  final GuideService service;

  @override
  State<SafetyGuidesScreen> createState() => _SafetyGuidesScreenState();
}

class _SafetyGuidesScreenState extends State<SafetyGuidesScreen> {
  late final List<SafetyGuide> _allGuides;
  final TextEditingController _searchController = TextEditingController();
  GuideCategory? _selectedCategory;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _allGuides = widget.service.getGuides();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SafetyGuide> get _filteredGuides {
    final normalized = _query.trim().toLowerCase();
    return _allGuides.where((guide) {
      final matchesCategory =
          _selectedCategory == null || guide.category == _selectedCategory;
      final matchesQuery = normalized.isEmpty ||
          guide.title.toLowerCase().contains(normalized) ||
          guide.summary.toLowerCase().contains(normalized) ||
          guide.category.label.toLowerCase().contains(normalized);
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

  void _openGuide(SafetyGuide guide) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SafetyGuideDetailScreen(guide: guide),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredGuides;

    return SafeArea(
      child: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: AppBreakpoints.maxContentWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Safety Guides', style: textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Offline protocols for fire, earthquake, flood, weather & more',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const StatusBadge(
                    label: 'Offline',
                    tone: StatusBadgeTone.info,
                    icon: AppIcons.guide,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Search input
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search fire, flood, weather, first aid...',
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

              // Category filter chips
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
                    for (final category in GuideCategory.values) ...[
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
                    ? 'All Emergency Guides'
                    : '${_selectedCategory!.label} Guidance',
                subtitle: '${filtered.length} offline protocol'
                    '${filtered.length == 1 ? '' : 's'} available',
                actionLabel:
                    (_selectedCategory != null || _query.trim().isNotEmpty)
                        ? 'Reset'
                        : null,
                onAction:
                    (_selectedCategory != null || _query.trim().isNotEmpty)
                        ? _clearFilters
                        : null,
              ),
              const SizedBox(height: AppSpacing.md),

              if (filtered.isEmpty)
                EmptyState(
                  icon: AppIcons.search,
                  title: 'No matching guides found',
                  message:
                      'Try another emergency keyword or reset the selected category filter.',
                  actionLabel: 'Show All Guides',
                  onAction: _clearFilters,
                )
              else
                ResponsiveGrid(
                  mobileColumns: 1,
                  tabletColumns: 2,
                  desktopColumns: 2,
                  tabletBreakpoint: 700,
                  children: filtered
                      .map(
                        (guide) => _GuideSummaryCard(
                          guide: guide,
                          onTap: () => _openGuide(guide),
                        ),
                      )
                      .toList(growable: false),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

(IconData, Color, Color, StatusBadgeTone) _categoryStyle(
  BuildContext context,
  GuideCategory category,
) {
  final safety = context.safetyColors;
  final colorScheme = Theme.of(context).colorScheme;

  return switch (category) {
    GuideCategory.fire => (
        AppIcons.fire,
        AppColors.safetyOrange,
        colorScheme.secondaryContainer,
        StatusBadgeTone.accent,
      ),
    GuideCategory.earthquake => (
        AppIcons.warning,
        safety.warning,
        safety.warningContainer,
        StatusBadgeTone.warning,
      ),
    GuideCategory.flood => (
        Icons.water_drop_outlined,
        safety.info,
        safety.infoContainer,
        StatusBadgeTone.info,
      ),
    GuideCategory.weather => (
        Icons.thunderstorm_outlined,
        colorScheme.primary,
        colorScheme.primaryContainer,
        StatusBadgeTone.neutral,
      ),
    GuideCategory.medical => (
        AppIcons.medical,
        safety.emergency,
        safety.emergencyContainer,
        StatusBadgeTone.emergency,
      ),
    GuideCategory.security => (
        AppIcons.security,
        colorScheme.primary,
        colorScheme.primaryContainer,
        StatusBadgeTone.info,
      ),
    GuideCategory.other => (
        AppIcons.info,
        safety.safe,
        safety.safeContainer,
        StatusBadgeTone.safe,
      ),
  };
}

class _GuideSummaryCard extends StatelessWidget {
  const _GuideSummaryCard({
    required this.guide,
    required this.onTap,
  });

  final SafetyGuide guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final (icon, iconColor, iconBg, tone) =
        _categoryStyle(context, guide.category);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: AppRadius.input,
                ),
                child: Icon(icon, size: AppIconSize.md, color: iconColor),
              ),
              const Spacer(),
              StatusBadge(label: guide.category.label, tone: tone),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(guide.title, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(guide.summary, style: textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(
                AppIcons.clock,
                size: 14,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${guide.readMinutes} min read • ${guide.doSteps.length} steps',
                style: textTheme.bodySmall,
              ),
              const Spacer(),
              Icon(
                AppIcons.chevronRight,
                size: AppIconSize.sm,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Focused detail view presenting structured Do, Don't, and emergency notes.
class SafetyGuideDetailScreen extends StatelessWidget {
  const SafetyGuideDetailScreen({
    super.key,
    required this.guide,
  });

  final SafetyGuide guide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final safety = context.safetyColors;
    final (icon, _, _, _) = _categoryStyle(context, guide.category);

    return Scaffold(
      appBar: AppBar(title: Text(guide.category.label)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppBreakpoints.maxFocusedWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero card
                Container(
                  padding: AppSpacing.cardPaddingLarge,
                  decoration: const BoxDecoration(
                    borderRadius: AppRadius.cardLarge,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.navyDark,
                        AppColors.navy,
                        AppColors.navyLight,
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.safetyOrange
                                  .withValues(alpha: 0.22),
                              borderRadius: AppRadius.input,
                            ),
                            child: Icon(
                              icon,
                              color: AppColors.safetyOrangeLight,
                              size: AppIconSize.md,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: AppSpacing.badgePadding,
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.14),
                              borderRadius: AppRadius.badge,
                            ),
                            child: Text(
                              '${guide.readMinutes} MIN READ',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        guide.title,
                        style: textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        guide.summary,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.84),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // What to do
                const SectionHeader(
                  title: 'What to Do',
                  subtitle: 'Follow these steps calmly in order',
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < guide.doSteps.length; i++) ...[
                        if (i > 0) ...[
                          const SizedBox(height: AppSpacing.md),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              AppIcons.checkCircle,
                              size: AppIconSize.sm,
                              color: safety.safe,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                guide.doSteps[i],
                                style: textTheme.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // What NOT to do
                const SectionHeader(
                  title: 'What Not to Do',
                  subtitle: 'Avoid these common safety hazards',
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  borderColor: safety.emergency.withValues(alpha: 0.35),
                  child: Column(
                    children: [
                      for (var i = 0; i < guide.dontSteps.length; i++) ...[
                        if (i > 0) ...[
                          const SizedBox(height: AppSpacing.md),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              AppIcons.error,
                              size: AppIconSize.sm,
                              color: safety.emergency,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                guide.dontSteps[i],
                                style: textTheme.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Critical emergency note
                AppCard(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
                  borderColor: AppColors.safetyOrange.withValues(alpha: 0.4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        AppIcons.info,
                        color: AppColors.safetyOrange,
                        size: AppIconSize.md,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Key Safety Note',
                              style: textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              guide.emergencyNote,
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
