import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/safety/emergency_banner.dart';
import '../widgets/safety/metric_tile.dart';
import '../widgets/safety/school_safe_logo.dart';

/// Responsive SchoolSafe dashboard displaying emergency status, overview metrics,
/// quick actions, and important safety information across mobile and web.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.statusLevel = EmergencyStatusLevel.allClear,
    this.statusTitle = 'Campus is operating safely',
    this.statusSubtitle =
        'No active emergency alerts. Local safety protocols and contacts are ready offline.',
    this.openIncidentCount = 0,
    this.checklistCompleted = 0,
    this.checklistTotal = 8,
    this.contactCount = 4,
    this.drillStatus = 'Ready',
    this.onEmergencyContacts,
    this.onReportIncident,
    this.onOpenIncidents,
    this.onOpenChecklist,
    this.onOpenGuide,
    this.onToggleTheme,
    this.isDarkMode = false,
  });

  final EmergencyStatusLevel statusLevel;
  final String statusTitle;
  final String statusSubtitle;
  final int openIncidentCount;
  final int checklistCompleted;
  final int checklistTotal;
  final int contactCount;
  final String drillStatus;

  final VoidCallback? onEmergencyContacts;
  final VoidCallback? onReportIncident;
  final VoidCallback? onOpenIncidents;
  final VoidCallback? onOpenChecklist;
  final VoidCallback? onOpenGuide;
  final VoidCallback? onToggleTheme;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final safety = context.safetyColors;

    final checklistPercent = checklistTotal == 0
        ? 0
        : ((checklistCompleted / checklistTotal) * 100).round();

    return SafeArea(
      child: SingleChildScrollView(
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top header
              Row(
                children: [
                  const SchoolSafeLogo(size: 44),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'School',
                                style: TextStyle(color: colorScheme.onSurface),
                              ),
                              const TextSpan(
                                text: 'Safe',
                                style: TextStyle(color: AppColors.safetyOrange),
                              ),
                            ],
                          ),
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Campus Safety Dashboard',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const StatusBadge(
                    label: 'Offline',
                    tone: StatusBadgeTone.safe,
                    icon: AppIcons.safe,
                  ),
                  if (onToggleTheme != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    IconButton(
                      tooltip: isDarkMode
                          ? 'Switch to light theme'
                          : 'Switch to dark theme',
                      onPressed: onToggleTheme,
                      icon: Icon(
                        isDarkMode ? AppIcons.themeLight : AppIcons.themeDark,
                        size: AppIconSize.md,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Emergency status banner
              EmergencyBanner(
                level: statusLevel,
                title: statusTitle,
                subtitle: statusSubtitle,
                actionLabel: 'Emergency Contacts',
                onAction: onEmergencyContacts ?? onOpenGuide,
              ),
              const SizedBox(height: AppSpacing.xxl),

              // School safety overview metrics
              const SectionHeader(
                title: 'Safety Overview',
                subtitle: 'Snapshot of current campus readiness',
              ),
              const SizedBox(height: AppSpacing.md),
              ResponsiveGrid(
                mobileColumns: 2,
                tabletColumns: 2,
                desktopColumns: 4,
                desktopBreakpoint: 860,
                children: [
                  MetricTile(
                    icon: AppIcons.incidentsFilled,
                    iconColor: openIncidentCount > 0
                        ? safety.warning
                        : colorScheme.secondary,
                    iconBackground: openIncidentCount > 0
                        ? safety.warningContainer
                        : colorScheme.secondaryContainer,
                    value: '$openIncidentCount',
                    label: 'Open Incidents',
                    caption: openIncidentCount == 0
                        ? 'No active reports'
                        : 'Needs review',
                    onTap: onOpenIncidents,
                  ),
                  MetricTile(
                    icon: AppIcons.checklistFilled,
                    iconColor: safety.safe,
                    iconBackground: safety.safeContainer,
                    value: '$checklistPercent%',
                    label: 'Checklist',
                    caption: '$checklistCompleted of $checklistTotal completed',
                    onTap: onOpenChecklist,
                  ),
                  MetricTile(
                    icon: AppIcons.contacts,
                    iconColor: safety.info,
                    iconBackground: safety.infoContainer,
                    value: '$contactCount',
                    label: 'Key Contacts',
                    caption: 'Saved offline',
                    onTap: onEmergencyContacts ?? onOpenGuide,
                  ),
                  MetricTile(
                    icon: AppIcons.security,
                    iconColor: colorScheme.primary,
                    iconBackground: colorScheme.primaryContainer,
                    value: drillStatus,
                    label: 'Drill Status',
                    caption: 'Procedures available',
                    onTap: onOpenGuide,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Quick actions
              const SectionHeader(
                title: 'Quick Actions',
                subtitle: 'Reach core safety tools in one tap',
              ),
              const SizedBox(height: AppSpacing.md),
              ResponsiveGrid(
                mobileColumns: 2,
                tabletColumns: 2,
                desktopColumns: 4,
                desktopBreakpoint: 860,
                children: [
                  _QuickActionCard(
                    icon: AppIcons.add,
                    iconColor: AppColors.white,
                    iconBackground: AppColors.safetyOrange,
                    title: 'Report Incident',
                    subtitle: 'Log a hazard',
                    onTap: onReportIncident ?? onOpenIncidents,
                  ),
                  _QuickActionCard(
                    icon: AppIcons.phone,
                    iconColor: safety.emergency,
                    iconBackground: safety.emergencyContainer,
                    title: 'Emergency Call',
                    subtitle: 'Key contacts',
                    onTap: onEmergencyContacts ?? onOpenGuide,
                  ),
                  _QuickActionCard(
                    icon: AppIcons.checklistFilled,
                    iconColor: safety.safe,
                    iconBackground: safety.safeContainer,
                    title: 'Safety Checklist',
                    subtitle: 'Daily checks',
                    onTap: onOpenChecklist,
                  ),
                  _QuickActionCard(
                    icon: AppIcons.guideFilled,
                    iconColor: safety.info,
                    iconBackground: safety.infoContainer,
                    title: 'Safety Guide',
                    subtitle: 'Offline steps',
                    onTap: onOpenGuide,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Important safety information
              SectionHeader(
                title: 'Important Safety Info',
                subtitle: 'Keep key locations and reminders visible',
                actionLabel: onOpenGuide != null ? 'View Guide' : null,
                onAction: onOpenGuide,
              ),
              const SizedBox(height: AppSpacing.md),
              ResponsiveGrid(
                mobileColumns: 1,
                tabletColumns: 2,
                desktopColumns: 2,
                tabletBreakpoint: 700,
                children: [
                  _SafetyInfoTile(
                    icon: AppIcons.evacuation,
                    iconColor: AppColors.safetyOrange,
                    iconBackground: colorScheme.secondaryContainer,
                    title: 'Primary Assembly Point',
                    description:
                        'North Playground (near Main Gate). Use the nearest marked exit during evacuation.',
                    badgeLabel: 'Evacuation',
                    badgeTone: StatusBadgeTone.accent,
                    onTap: onOpenGuide,
                  ),
                  _SafetyInfoTile(
                    icon: AppIcons.medical,
                    iconColor: safety.emergency,
                    iconBackground: safety.emergencyContainer,
                    title: 'First-Aid & Medical Room',
                    description:
                        'Located on the Ground Floor, Block A beside the school reception desk.',
                    badgeLabel: 'Medical',
                    badgeTone: StatusBadgeTone.emergency,
                    onTap: onOpenGuide,
                  ),
                  _SafetyInfoTile(
                    icon: AppIcons.fire,
                    iconColor: safety.warning,
                    iconBackground: safety.warningContainer,
                    title: 'Fire Safety Reminder',
                    description:
                        'Keep corridors, stairwells, and extinguisher stations clear at all times.',
                    badgeLabel: 'Reminder',
                    badgeTone: StatusBadgeTone.warning,
                    onTap: onOpenChecklist,
                  ),
                  _SafetyInfoTile(
                    icon: AppIcons.info,
                    iconColor: safety.info,
                    iconBackground: safety.infoContainer,
                    title: 'Offline Ready Notice',
                    description:
                        'Safety guides and saved data stay available locally without mobile data or Wi-Fi.',
                    badgeLabel: 'Offline',
                    badgeTone: StatusBadgeTone.info,
                    onTap: onOpenGuide,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: AppSpacing.cardPadding,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: AppRadius.input,
            ),
            child: Icon(icon, size: AppIconSize.md, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  style: textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyInfoTile extends StatelessWidget {
  const _SafetyInfoTile({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.description,
    required this.badgeLabel,
    required this.badgeTone,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String description;
  final String badgeLabel;
  final StatusBadgeTone badgeTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      padding: AppSpacing.cardPadding,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: AppRadius.input,
            ),
            child: Icon(icon, size: AppIconSize.md, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: textTheme.titleSmall),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(label: badgeLabel, tone: badgeTone),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(description, style: textTheme.bodySmall),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(
              AppIcons.chevronRight,
              size: AppIconSize.sm,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
  }
}
