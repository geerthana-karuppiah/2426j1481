import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';

/// Responsive Evacuation tab showing assembly zones and exit route readiness.
class EvacuationScreen extends StatelessWidget {
  const EvacuationScreen({
    super.key,
    this.onOpenGuides,
  });

  final VoidCallback? onOpenGuides;

  @override
  Widget build(BuildContext context) {
    final safety = context.safetyColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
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
                        Text('Evacuation', style: textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Exit routes and assembly zones',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const StatusBadge(
                    label: 'Offline',
                    tone: StatusBadgeTone.safe,
                    icon: AppIcons.safe,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              ResponsiveGrid(
                mobileColumns: 1,
                tabletColumns: 2,
                desktopColumns: 2,
                tabletBreakpoint: 680,
                children: [
                  AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: AppRadius.input,
                          ),
                          child: const Icon(
                            AppIcons.evacuation,
                            color: AppColors.safetyOrange,
                            size: AppIconSize.md,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Primary Assembly Point',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                'North Playground — follow green exit signs from Block A & B.',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: safety.infoContainer,
                            borderRadius: AppRadius.input,
                          ),
                          child: Icon(
                            AppIcons.location,
                            color: safety.info,
                            size: AppIconSize.md,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Secondary Zone',
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                'South Sports Field — use when the main gate exit is blocked.',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              const SectionHeader(
                title: 'Campus Route Map',
                subtitle: 'Interactive floor exits and evacuation paths',
              ),
              const SizedBox(height: AppSpacing.md),
              EmptyState(
                icon: AppIcons.evacuation,
                title: 'Interactive routes coming next',
                message:
                    'Building exit steps and drill timers will appear here. Review emergency procedures in Guides meanwhile.',
                actionLabel:
                    onOpenGuides != null ? 'Open Safety Guides' : null,
                onAction: onOpenGuides,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
