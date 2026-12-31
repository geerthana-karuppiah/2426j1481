import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/safety/school_safe_logo.dart';

/// Responsive Profile & Preferences tab displaying app identity, theme toggle,
/// and offline storage details on mobile and web.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.isDarkMode = false,
    this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final safety = context.safetyColors;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: AppBreakpoints.maxFocusedWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Profile', style: textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Preferences and device safety settings',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),

              // Identity card
              AppCard(
                child: Row(
                  children: [
                    const SchoolSafeLogo(size: 56),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SchoolSafe Member', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Offline local profile • No login required',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const StatusBadge(
                      label: 'Local',
                      tone: StatusBadgeTone.safe,
                      icon: AppIcons.safe,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              const SectionHeader(title: 'Preferences'),
              const SizedBox(height: AppSpacing.md),
              ResponsiveGrid(
                mobileColumns: 1,
                tabletColumns: 2,
                desktopColumns: 2,
                tabletBreakpoint: 680,
                children: [
                  AppCard(
                    onTap: onToggleTheme,
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: AppRadius.input,
                          ),
                          child: Icon(
                            isDarkMode ? AppIcons.themeDark : AppIcons.themeLight,
                            color: AppColors.safetyOrange,
                            size: AppIconSize.md,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Appearance', style: textTheme.titleSmall),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                isDarkMode
                                    ? 'Dark mode enabled'
                                    : 'Light mode enabled',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (onToggleTheme != null)
                          Switch(
                            value: isDarkMode,
                            onChanged: (_) => onToggleTheme!(),
                          ),
                      ],
                    ),
                  ),
                  AppCard(
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: safety.infoContainer,
                            borderRadius: AppRadius.input,
                          ),
                          child: Icon(
                            AppIcons.info,
                            color: safety.info,
                            size: AppIconSize.md,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Offline Storage', style: textTheme.titleSmall),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                'SchoolSafe v1.0.0 • All safety data stays on this device.',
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
            ],
          ),
        ),
      ),
    );
  }
}
