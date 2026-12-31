import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/status_badge.dart';

/// Safety Checklist tab for daily inspections and emergency drill verification.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({
    super.key,
    this.onOpenGuides,
  });

  final VoidCallback? onOpenGuides;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Checklist', style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Daily checks and drill readiness',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const StatusBadge(
                label: 'Ready',
                tone: StatusBadgeTone.safe,
                icon: AppIcons.checkCircle,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          EmptyState(
            icon: AppIcons.checklistFilled,
            title: 'Checklists will sync here',
            message:
                'Interactive inspection and drill tasks saved offline will be added in the next milestone.',
            actionLabel: onOpenGuides != null ? 'View Safety Guides' : null,
            onAction: onOpenGuides,
          ),
        ],
      ),
    );
  }
}
