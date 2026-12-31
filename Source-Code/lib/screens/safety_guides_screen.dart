import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';

/// Responsive Safety Guides tab listing offline-ready emergency protocols.
class SafetyGuidesScreen extends StatelessWidget {
  const SafetyGuidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final safety = context.safetyColors;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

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
                        Text('Safety Guides', style: textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Offline emergency instructions',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const StatusBadge(
                    label: 'Offline',
                    tone: StatusBadgeTone.info,
                    icon: AppIcons.guide,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(
                title: 'Core Protocols',
                subtitle: 'Quick steps available without internet',
              ),
              const SizedBox(height: AppSpacing.md),
              ResponsiveGrid(
                mobileColumns: 1,
                tabletColumns: 2,
                desktopColumns: 2,
                tabletBreakpoint: 700,
                children: [
                  _ProtocolPreviewCard(
                    icon: AppIcons.fire,
                    iconColor: safety.warning,
                    iconBackground: safety.warningContainer,
                    title: 'Fire Emergency',
                    subtitle:
                        'Sound alarm, stay low, use stairs, gather at North Playground.',
                    badgeLabel: 'Fire',
                    badgeTone: StatusBadgeTone.warning,
                  ),
                  _ProtocolPreviewCard(
                    icon: AppIcons.medical,
                    iconColor: safety.emergency,
                    iconBackground: safety.emergencyContainer,
                    title: 'Medical First Aid',
                    subtitle:
                        'Keep the area clear, alert the medical room, stay with the student.',
                    badgeLabel: 'Medical',
                    badgeTone: StatusBadgeTone.emergency,
                  ),
                  _ProtocolPreviewCard(
                    icon: AppIcons.evacuation,
                    iconColor: AppColors.safetyOrange,
                    iconBackground: colorScheme.secondaryContainer,
                    title: 'Evacuation Drill',
                    subtitle:
                        'Form single-file lines, bring attendance roster, complete headcount.',
                    badgeLabel: 'Drill',
                    badgeTone: StatusBadgeTone.accent,
                  ),
                  _ProtocolPreviewCard(
                    icon: AppIcons.security,
                    iconColor: safety.info,
                    iconBackground: safety.infoContainer,
                    title: 'Campus Lockdown',
                    subtitle:
                        'Secure doors, silence devices, stay away from windows until all-clear.',
                    badgeLabel: 'Security',
                    badgeTone: StatusBadgeTone.info,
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

class _ProtocolPreviewCard extends StatelessWidget {
  const _ProtocolPreviewCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.badgeTone,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final StatusBadgeTone badgeTone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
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
                    Expanded(child: Text(title, style: textTheme.titleSmall)),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(label: badgeLabel, tone: badgeTone),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(subtitle, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
