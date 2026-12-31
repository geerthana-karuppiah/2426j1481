import 'package:material_ui/material_ui.dart';

import '../models/search_result.dart';
import '../services/campus_status_service.dart';
import '../services/education_service.dart';
import '../services/evacuation_service.dart';
import '../services/guide_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../utils/safety_search.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';
import 'evacuation_screen.dart';
import 'safety_guides_screen.dart';
import 'safety_library_screen.dart';

/// Unified Search & Category Filter screen spanning emergency guides,
/// emergency types (evacuation procedures), and safety information.
class SafetySearchScreen extends StatefulWidget {
  const SafetySearchScreen({
    super.key,
    this.guideService = const GuideService(),
    this.evacuationService = const EvacuationService(),
    this.educationService = const EducationService(),
    this.campusStatusService = const CampusStatusService(),
  });

  final GuideService guideService;
  final EvacuationService evacuationService;
  final EducationService educationService;
  final CampusStatusService campusStatusService;

  @override
  State<SafetySearchScreen> createState() => _SafetySearchScreenState();
}

class _SafetySearchScreenState extends State<SafetySearchScreen> {
  static const List<String> _emergencyCategories = [
    'Fire',
    'Earthquake',
    'Flood',
    'Weather',
    'Medical',
    'Lockdown',
    'First Aid',
    'Evacuation',
  ];

  static const List<String> _quickQueries = [
    'Extinguisher',
    'Stairs',
    'Assembly',
    'Lightning',
    'Offline',
  ];

  final TextEditingController _searchController = TextEditingController();
  late final List<SafetySearchItem> _index;

  String _query = '';
  SearchDomain? _selectedDomain;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _index = SafetySearch.buildIndex(
      guides: widget.guideService.getGuides(),
      plans: widget.evacuationService.getEvacuationPlans(),
      lessons: widget.educationService.getLessons(),
      notices: widget.campusStatusService.getSafetyNotices(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SafetySearchItem> get _results => SafetySearch.searchIndex(
        _index,
        query: _query,
        domain: _selectedDomain,
        categoryFilter: _selectedCategory,
      );

  int _domainCount(SearchDomain domain) => SafetySearch.searchIndex(
        _index,
        query: _query,
        domain: domain,
        categoryFilter: _selectedCategory,
      ).length;

  void _clearAll() {
    setState(() {
      _query = '';
      _selectedDomain = null;
      _selectedCategory = null;
      _searchController.clear();
    });
  }

  void _applySuggestion(String text) {
    _searchController.text = text;
    setState(() => _query = text);
  }

  void _openItem(SafetySearchItem item) {
    if (item.guide != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SafetyGuideDetailScreen(guide: item.guide!),
        ),
      );
      return;
    }
    if (item.lesson != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SafetyLessonDetailScreen(lesson: item.lesson!),
        ),
      );
      return;
    }
    if (item.plan != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(item.plan!.title)),
            body: const EvacuationScreen(),
          ),
        ),
      );
      return;
    }
    if (item.notice != null) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(item.notice!.title),
          content: Text(item.notice!.description),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final results = _results;
    final hasFilters = _query.trim().isNotEmpty ||
        _selectedDomain != null ||
        _selectedCategory != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Search Safety Hub')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppBreakpoints.maxContentWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Find Guides & Safety Info',
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Search across emergency guides, emergency types, procedures & campus safety info',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),

                // Search input
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search fire, flood, stairs, assembly, first aid...',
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
                const SizedBox(height: AppSpacing.sm),

                // Quick suggestions
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text('Try: ', style: textTheme.labelSmall),
                      for (final suggestion in _quickQueries) ...[
                        const SizedBox(width: AppSpacing.xs),
                        ActionChip(
                          label: Text(suggestion),
                          onPressed: () => _applySuggestion(suggestion),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Domain filter chips with live counts
                const SectionHeader(title: 'Filter by Section'),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(
                          'All (${SafetySearch.searchIndex(_index, query: _query, categoryFilter: _selectedCategory).length})',
                        ),
                        selected: _selectedDomain == null,
                        onSelected: (_) =>
                            setState(() => _selectedDomain = null),
                      ),
                      for (final domain in SearchDomain.values) ...[
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text(
                            '${domain.label} (${_domainCount(domain)})',
                          ),
                          selected: _selectedDomain == domain,
                          onSelected: (_) => setState(
                            () => _selectedDomain =
                                _selectedDomain == domain ? null : domain,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Emergency type / category chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _emergencyCategories.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.sm),
                        FilterChip(
                          label: Text(_emergencyCategories[i]),
                          selected:
                              _selectedCategory == _emergencyCategories[i],
                          onSelected: (selected) => setState(
                            () => _selectedCategory =
                                selected ? _emergencyCategories[i] : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                SectionHeader(
                  title: 'Results',
                  subtitle: '${results.length} match'
                      '${results.length == 1 ? '' : 'es'} found offline',
                  actionLabel: hasFilters ? 'Clear All' : null,
                  onAction: hasFilters ? _clearAll : null,
                ),
                const SizedBox(height: AppSpacing.md),

                if (results.isEmpty)
                  EmptyState(
                    icon: AppIcons.search,
                    title: 'No safety items matched',
                    message:
                        'Try a broader keyword or clear the active section/category filters.',
                    actionLabel: 'Reset Search & Filters',
                    onAction: _clearAll,
                  )
                else
                  ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 2,
                    tabletBreakpoint: 700,
                    children: results
                        .map(
                          (item) => _SearchResultCard(
                            item: item,
                            onTap: () => _openItem(item),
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

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.item,
    required this.onTap,
  });

  final SafetySearchItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;

    final (IconData icon, Color iconColor, Color iconBg, StatusBadgeTone tone) =
        switch (item.domain) {
      SearchDomain.guides => (
          AppIcons.guideFilled,
          safety.info,
          safety.infoContainer,
          StatusBadgeTone.info,
        ),
      SearchDomain.emergencyTypes => (
          AppIcons.evacuation,
          AppColors.safetyOrange,
          colorScheme.secondaryContainer,
          StatusBadgeTone.accent,
        ),
      SearchDomain.safetyInfo => (
          AppIcons.shieldFilled,
          safety.safe,
          safety.safeContainer,
          StatusBadgeTone.safe,
        ),
    };

    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppRadius.input,
            ),
            child: Icon(icon, color: iconColor, size: AppIconSize.md),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    StatusBadge(label: item.domain.label, tone: tone),
                    StatusBadge(
                      label: item.categoryLabel,
                      tone: StatusBadgeTone.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(item.title, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  item.summary,
                  style: textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            AppIcons.chevronRight,
            size: AppIconSize.sm,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
