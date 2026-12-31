import 'package:material_ui/material_ui.dart';

import '../models/checklist_item.dart';
import '../services/checklist_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';

/// Interactive emergency readiness checklist with checkboxes, live completion
/// percentage, category filters, and offline progress persistence.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({
    super.key,
    this.service = const ChecklistService(),
    this.onOpenGuides,
    this.onProgressChanged,
  });

  final ChecklistService service;
  final VoidCallback? onOpenGuides;

  /// Optional callback invoked whenever completed/total counts change.
  final void Function(int completed, int total)? onProgressChanged;

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  List<ChecklistItem> _items = const [];
  ChecklistCategory? _selectedCategory;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _items = widget.service.getDefaultItems();
    _loadChecklist();
  }

  Future<void> _loadChecklist() async {
    final loaded = await widget.service.loadItems();
    if (!mounted) return;
    setState(() {
      _items = loaded;
      _isLoading = false;
    });
    _notifyProgress();
  }

  int get _completedCount => _items.where((item) => item.isCompleted).length;
  int get _totalCount => _items.length;
  double get _progress => _totalCount == 0 ? 0 : _completedCount / _totalCount;
  int get _percent => (_progress * 100).round();

  int get _remainingCritical => _items
      .where((item) => item.isCritical && !item.isCompleted)
      .length;

  List<ChecklistItem> get _visibleItems {
    if (_selectedCategory == null) return _items;
    return _items
        .where((item) => item.category == _selectedCategory)
        .toList(growable: false);
  }

  void _notifyProgress() {
    widget.onProgressChanged?.call(_completedCount, _totalCount);
  }

  Future<void> _toggleItem(String id) async {
    final updated = _items
        .map(
          (item) => item.id == id
              ? item.copyWith(isCompleted: !item.isCompleted)
              : item,
        )
        .toList(growable: false);

    setState(() => _items = updated);
    _notifyProgress();

    final completedIds = updated
        .where((item) => item.isCompleted)
        .map((item) => item.id)
        .toSet();
    await widget.service.saveCompletedIds(completedIds);
  }

  Future<void> _markAllComplete() async {
    final updated =
        _items.map((item) => item.copyWith(isCompleted: true)).toList();
    setState(() => _items = updated);
    _notifyProgress();
    await widget.service.saveCompletedIds(updated.map((e) => e.id).toSet());
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset checklist?'),
        content: const Text(
          'This clears all checked items so you can start a fresh safety inspection or drill.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.safetyOrange,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final resetItems =
        _items.map((item) => item.copyWith(isCompleted: false)).toList();
    setState(() => _items = resetItems);
    _notifyProgress();
    await widget.service.resetAll();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final visible = _visibleItems;
    final isAllDone = _totalCount > 0 && _completedCount == _totalCount;

    return SafeArea(
      child: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: AppBreakpoints.maxFocusedWidth,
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
                        Text('Emergency Checklist',
                            style: textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Track daily readiness and drill tasks offline',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  StatusBadge(
                    label: isAllDone ? 'Complete' : '$_percent% Done',
                    tone: isAllDone
                        ? StatusBadgeTone.safe
                        : StatusBadgeTone.accent,
                    icon: isAllDone ? AppIcons.checkCircle : AppIcons.clock,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Progress summary hero card
              _ProgressHeroCard(
                completedCount: _completedCount,
                totalCount: _totalCount,
                percent: _percent,
                progress: _progress,
                remainingCritical: _remainingCritical,
                isLoading: _isLoading,
                onMarkAll: isAllDone ? null : _markAllComplete,
                onReset: _completedCount > 0 ? _confirmReset : null,
              ),
              const SizedBox(height: AppSpacing.xl),

              // Category breakdown pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text('All ($_completedCount/$_totalCount)'),
                      selected: _selectedCategory == null,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = null),
                    ),
                    for (final category in ChecklistCategory.values) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Builder(
                        builder: (context) {
                          final catItems = _items
                              .where((item) => item.category == category)
                              .toList(growable: false);
                          final catDone =
                              catItems.where((item) => item.isCompleted).length;
                          return ChoiceChip(
                            label: Text(
                              '${category.label} ($catDone/${catItems.length})',
                            ),
                            selected: _selectedCategory == category,
                            onSelected: (_) => setState(
                              () => _selectedCategory =
                                  _selectedCategory == category
                                      ? null
                                      : category,
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              SectionHeader(
                title: _selectedCategory == null
                    ? 'All Readiness Tasks'
                    : _selectedCategory!.label,
                subtitle: 'Tap any item to mark it complete',
                actionLabel: widget.onOpenGuides != null ? 'Guides' : null,
                onAction: widget.onOpenGuides,
              ),
              const SizedBox(height: AppSpacing.md),

              // Interactive checklist items
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                _ChecklistTaskCard(
                  item: visible[i],
                  onToggle: () => _toggleItem(visible[i].id),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressHeroCard extends StatelessWidget {
  const _ProgressHeroCard({
    required this.completedCount,
    required this.totalCount,
    required this.percent,
    required this.progress,
    required this.remainingCritical,
    required this.isLoading,
    this.onMarkAll,
    this.onReset,
  });

  final int completedCount;
  final int totalCount;
  final int percent;
  final double progress;
  final int remainingCritical;
  final bool isLoading;
  final VoidCallback? onMarkAll;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final allComplete = totalCount > 0 && completedCount == totalCount;

    return Container(
      padding: AppSpacing.cardPaddingLarge,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardLarge,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.navyDark,
            AppColors.navy,
            AppColors.navyLight,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'READINESS PROGRESS',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.safetyOrangeLight,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$percent%',
                    style: textTheme.displaySmall?.copyWith(
                      fontSize: 40,
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$completedCount of $totalCount done',
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    allComplete
                        ? 'All safety checks complete'
                        : '$remainingCritical critical left',
                    style: textTheme.bodySmall?.copyWith(
                      color: allComplete
                          ? AppColors.safeDark
                          : AppColors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ClipRRect(
            borderRadius: AppRadius.badge,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: isLoading ? null : value,
                  minHeight: 8,
                  backgroundColor: AppColors.white.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    allComplete ? AppColors.safeDark : AppColors.safetyOrange,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (onMarkAll != null)
                FilledButton.icon(
                  onPressed: onMarkAll,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.safetyOrange,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(0, 40),
                  ),
                  icon: const Icon(AppIcons.checkCircle, size: AppIconSize.sm),
                  label: const Text('Mark All Done'),
                ),
              if (onReset != null)
                OutlinedButton.icon(
                  onPressed: onReset,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.white,
                    side: BorderSide(
                      color: AppColors.white.withValues(alpha: 0.35),
                    ),
                    minimumSize: const Size(0, 40),
                  ),
                  icon: const Icon(AppIcons.refresh, size: AppIconSize.sm),
                  label: const Text('Reset'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChecklistTaskCard extends StatelessWidget {
  const _ChecklistTaskCard({
    required this.item,
    required this.onToggle,
  });

  final ChecklistItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;

    return AppCard(
      onTap: onToggle,
      borderColor: item.isCompleted ? safety.safe.withValues(alpha: 0.45) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Checkbox(
              value: item.isCompleted,
              activeColor: safety.safe,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              onChanged: (_) => onToggle(),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: textTheme.titleSmall?.copyWith(
                          decoration: item.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: item.isCompleted
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (item.isCritical) ...[
                      const SizedBox(width: AppSpacing.sm),
                      StatusBadge(
                        label: 'Critical',
                        tone: item.isCompleted
                            ? StatusBadgeTone.safe
                            : StatusBadgeTone.emergency,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(item.description, style: textTheme.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                StatusBadge(
                  label: item.category.label,
                  tone: StatusBadgeTone.neutral,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
