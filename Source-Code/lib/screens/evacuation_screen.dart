import 'package:material_ui/material_ui.dart';

import '../models/evacuation_plan.dart';
import '../services/evacuation_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';

/// Interactive Evacuation Plans screen with school emergency procedures,
/// assembly points, and step-by-step instructions.
class EvacuationScreen extends StatefulWidget {
  const EvacuationScreen({
    super.key,
    this.service = const EvacuationService(),
    this.onOpenGuides,
  });

  final EvacuationService service;
  final VoidCallback? onOpenGuides;

  @override
  State<EvacuationScreen> createState() => _EvacuationScreenState();
}

class _EvacuationScreenState extends State<EvacuationScreen> {
  late final List<AssemblyPoint> _assemblyPoints;
  late final List<EvacuationPlan> _plans;
  late String _selectedPlanId;
  final Map<String, Set<int>> _checkedSteps = {};

  @override
  void initState() {
    super.initState();
    _assemblyPoints = widget.service.getAssemblyPoints();
    _plans = widget.service.getEvacuationPlans();
    _selectedPlanId = _plans.first.id;
  }

  EvacuationPlan get _activePlan =>
      _plans.firstWhere((plan) => plan.id == _selectedPlanId);

  Set<int> _completedFor(String planId) =>
      _checkedSteps.putIfAbsent(planId, () => <int>{});

  void _toggleStep(String planId, int stepNumber) {
    setState(() {
      final completed = _completedFor(planId);
      if (completed.contains(stepNumber)) {
        completed.remove(stepNumber);
      } else {
        completed.add(stepNumber);
      }
    });
  }

  void _resetSteps(String planId) {
    setState(() => _completedFor(planId).clear());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final safety = context.safetyColors;

    final plan = _activePlan;
    final completed = _completedFor(plan.id);
    final totalSteps = plan.steps.length;
    final progress = totalSteps == 0 ? 0.0 : completed.length / totalSteps;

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
                        Text('Evacuation Plans', style: textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Emergency procedures, assembly zones & step-by-step guides',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const StatusBadge(
                    label: 'Offline',
                    tone: StatusBadgeTone.safe,
                    icon: AppIcons.safe,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Scenario selector chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < _plans.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.sm),
                      ChoiceChip(
                        avatar: Icon(
                          _scenarioIcon(_plans[i].scenario),
                          size: AppIconSize.xs,
                          color: _plans[i].id == _selectedPlanId
                              ? colorScheme.onSecondaryContainer
                              : colorScheme.onSurfaceVariant,
                        ),
                        label: Text(_plans[i].shortLabel),
                        selected: _plans[i].id == _selectedPlanId,
                        onSelected: (_) {
                          setState(() => _selectedPlanId = _plans[i].id);
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Active procedure summary hero card
              _PlanHeroCard(
                plan: plan,
                completedCount: completed.length,
                totalSteps: totalSteps,
                progress: progress,
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Step-by-step instructions
              SectionHeader(
                title: 'Step-by-Step Instructions',
                subtitle: 'Tap each step to track progress during a drill',
                actionLabel: completed.isNotEmpty ? 'Reset' : null,
                onAction:
                    completed.isNotEmpty ? () => _resetSteps(plan.id) : null,
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < plan.steps.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                _StepCard(
                  step: plan.steps[i],
                  isCompleted: completed.contains(plan.steps[i].stepNumber),
                  onTap: () => _toggleStep(plan.id, plan.steps[i].stepNumber),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),

              // Assembly points
              const SectionHeader(
                title: 'Assembly Points',
                subtitle: 'Designated safe zones and exit corridors',
              ),
              const SizedBox(height: AppSpacing.md),
              ResponsiveGrid(
                mobileColumns: 1,
                tabletColumns: 2,
                desktopColumns: 3,
                tabletBreakpoint: 680,
                desktopBreakpoint: 920,
                children: _assemblyPoints
                    .map((point) => _AssemblyPointCard(point: point))
                    .toList(growable: false),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Key safety reminders
              SectionHeader(
                title: 'Important Reminders',
                subtitle: 'Critical rules for every evacuation',
                actionLabel: widget.onOpenGuides != null ? 'Open Guides' : null,
                onAction: widget.onOpenGuides,
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                color: safety.warningContainer.withValues(alpha: 0.45),
                borderColor: safety.warning.withValues(alpha: 0.3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < plan.keyReminders.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            AppIcons.warning,
                            size: AppIconSize.sm,
                            color: safety.warning,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              plan.keyReminders[i],
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _scenarioIcon(EvacuationScenario scenario) => switch (scenario) {
      EvacuationScenario.fire => AppIcons.fire,
      EvacuationScenario.earthquake => AppIcons.warning,
      EvacuationScenario.weather => AppIcons.shield,
      EvacuationScenario.lockdown => AppIcons.security,
    };

class _PlanHeroCard extends StatelessWidget {
  const _PlanHeroCard({
    required this.plan,
    required this.completedCount,
    required this.totalSteps,
    required this.progress,
  });

  final EvacuationPlan plan;
  final int completedCount;
  final int totalSteps;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
            children: [
              Container(
                padding: AppSpacing.badgePadding,
                decoration: BoxDecoration(
                  color: AppColors.safetyOrange.withValues(alpha: 0.22),
                  borderRadius: AppRadius.badge,
                  border: Border.all(
                    color: AppColors.safetyOrange.withValues(alpha: 0.55),
                  ),
                ),
                child: Text(
                  '${plan.shortLabel.toUpperCase()} PROCEDURE',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.safetyOrangeLight,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.14),
                  borderRadius: AppRadius.input,
                ),
                child: Icon(
                  _scenarioIcon(plan.scenario),
                  color: AppColors.white,
                  size: AppIconSize.md,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            plan.title,
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            plan.summary,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.white.withValues(alpha: 0.84),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(
                AppIcons.location,
                size: AppIconSize.xs,
                color: AppColors.safetyOrangeLight,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  plan.destinationHint,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: AppRadius.badge,
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: AppColors.white.withValues(alpha: 0.18),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.safetyOrange,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '$completedCount / $totalSteps steps',
                style: textTheme.labelSmall?.copyWith(color: AppColors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.isCompleted,
    required this.onTap,
  });

  final EvacuationStep step;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;

    return AppCard(
      onTap: onTap,
      borderColor: isCompleted ? safety.safe.withValues(alpha: 0.5) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCompleted ? safety.safe : AppColors.navy,
              borderRadius: AppRadius.input,
            ),
            child: isCompleted
                ? const Icon(
                    Icons.check_rounded,
                    color: AppColors.white,
                    size: AppIconSize.sm,
                  )
                : Text(
                    '${step.stepNumber}',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: textTheme.titleSmall?.copyWith(
                    decoration:
                        isCompleted ? TextDecoration.lineThrough : null,
                    color: isCompleted
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(step.instruction, style: textTheme.bodySmall),
                if (step.safetyTip != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: AppRadius.input,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          AppIcons.info,
                          size: 14,
                          color: colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            step.safetyTip!,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AssemblyPointCard extends StatelessWidget {
  const _AssemblyPointCard({required this.point});

  final AssemblyPoint point;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final safety = context.safetyColors;
    final colorScheme = Theme.of(context).colorScheme;

    final (IconData icon, Color iconColor, Color iconBg, StatusBadgeTone tone) =
        point.isPrimary
            ? (
                AppIcons.evacuation,
                AppColors.safetyOrange,
                colorScheme.secondaryContainer,
                StatusBadgeTone.accent,
              )
            : (point.isIndoorShelter
                ? (
                    AppIcons.shieldFilled,
                    safety.info,
                    safety.infoContainer,
                    StatusBadgeTone.info,
                  )
                : (
                    AppIcons.location,
                    safety.safe,
                    safety.safeContainer,
                    StatusBadgeTone.safe,
                  ));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: AppRadius.input,
                ),
                child: Icon(icon, color: iconColor, size: AppIconSize.md),
              ),
              const Spacer(),
              StatusBadge(label: point.zoneLabel, tone: tone),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(point.name, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(point.landmark, style: textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Exit routes',
            style: textTheme.labelSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: point.exitRoutes
                .map(
                  (route) => StatusBadge(
                    label: route,
                    tone: StatusBadgeTone.neutral,
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(point.capacityHint, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
