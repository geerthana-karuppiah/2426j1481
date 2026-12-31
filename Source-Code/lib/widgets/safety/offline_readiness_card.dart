import 'package:material_ui/material_ui.dart';

import '../../services/offline_readiness_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_spacing.dart';
import '../common/app_card.dart';
import '../common/status_badge.dart';

/// Compact verification card showing that essential safety guides, evacuation
/// instructions, and checklist tasks are bundled and available offline.
class OfflineReadinessCard extends StatelessWidget {
  const OfflineReadinessCard({
    super.key,
    this.service = const OfflineReadinessService(),
  });

  final OfflineReadinessService service;

  @override
  Widget build(BuildContext context) {
    final report = service.inspect();
    final textTheme = Theme.of(context).textTheme;
    final safety = context.safetyColors;

    return AppCard(
      borderColor: report.isFullyReady
          ? safety.safe.withValues(alpha: 0.45)
          : safety.warning.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: report.isFullyReady
                      ? safety.safeContainer
                      : safety.warningContainer,
                  borderRadius: AppRadius.input,
                ),
                child: Icon(
                  report.isFullyReady ? AppIcons.safe : AppIcons.warning,
                  color: report.isFullyReady ? safety.safe : safety.warning,
                  size: AppIconSize.sm,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Offline Readiness Check', style: textTheme.titleSmall),
                    Text(
                      report.isFullyReady
                          ? 'Essential tools work without internet'
                          : 'Some offline resources are missing',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: report.isFullyReady ? 'Ready' : 'Check',
                tone: report.isFullyReady
                    ? StatusBadgeTone.safe
                    : StatusBadgeTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              StatusBadge(
                label: '${report.guideCount} Safety Guides',
                tone: report.guidesReady
                    ? StatusBadgeTone.safe
                    : StatusBadgeTone.warning,
                icon: AppIcons.checkCircle,
              ),
              StatusBadge(
                label: '${report.evacuationPlanCount} Evacuation Plans',
                tone: report.evacuationReady
                    ? StatusBadgeTone.safe
                    : StatusBadgeTone.warning,
                icon: AppIcons.checkCircle,
              ),
              StatusBadge(
                label: '${report.assemblyPointCount} Assembly Zones',
                tone: report.evacuationReady
                    ? StatusBadgeTone.safe
                    : StatusBadgeTone.warning,
                icon: AppIcons.checkCircle,
              ),
              StatusBadge(
                label: '${report.checklistTaskCount} Checklist Tasks',
                tone: report.checklistReady
                    ? StatusBadgeTone.safe
                    : StatusBadgeTone.warning,
                icon: AppIcons.checkCircle,
              ),
              StatusBadge(
                label: '${report.contactCount} Sample Contacts',
                tone: report.contactsReady
                    ? StatusBadgeTone.info
                    : StatusBadgeTone.warning,
                icon: AppIcons.contacts,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
