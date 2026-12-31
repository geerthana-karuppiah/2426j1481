import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/safety/school_safe_logo.dart';

/// Responsive welcome screen introducing SchoolSafe's purpose with clear
/// "Get Started" and "Explore" entry actions on mobile and web.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    this.onGetStarted,
    this.onExplore,
  });

  final VoidCallback? onGetStarted;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final safety = context.safetyColors;
    final isWide = context.screenWidth >= AppBreakpoints.mobile;
    final padding = context.responsivePagePadding;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ResponsiveContainer(
                maxWidth: 920,
                padding: padding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight -
                            padding.top -
                            padding.bottom)
                        .clamp(0.0, double.infinity),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Brand header
                          Row(
                            children: [
                              const SchoolSafeLogo(size: 52),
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
                                            style: TextStyle(
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                          const TextSpan(
                                            text: 'Safe',
                                            style: TextStyle(
                                              color: AppColors.safetyOrange,
                                            ),
                                          ),
                                        ],
                                      ),
                                      style: textTheme.headlineSmall,
                                    ),
                                    Text(
                                      'Campus Safety & Emergency Hub',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const StatusBadge(
                                label: 'Offline Ready',
                                tone: StatusBadgeTone.safe,
                                icon: AppIcons.safe,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxl),

                          // Hero purpose card
                          Container(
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
                                  color: AppColors.navy.withValues(alpha: 0.18),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: AppSpacing.badgePadding,
                                  decoration: BoxDecoration(
                                    color: AppColors.safetyOrange
                                        .withValues(alpha: 0.2),
                                    borderRadius: AppRadius.badge,
                                    border: Border.all(
                                      color: AppColors.safetyOrange
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Text(
                                    'CAMPUS SAFETY MADE SIMPLE',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.safetyOrangeLight,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  'Stay prepared, informed, and safe every school day.',
                                  style: textTheme.headlineMedium?.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'SchoolSafe brings incident reporting, safety checklists, '
                                  'and emergency procedures into one dependable app that '
                                  'works even without an internet connection.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color:
                                        AppColors.white.withValues(alpha: 0.82),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // Responsive feature highlights
                          ResponsiveGrid(
                            mobileColumns: 1,
                            tabletColumns: 3,
                            desktopColumns: 3,
                            tabletBreakpoint: 720,
                            desktopBreakpoint: 900,
                            children: [
                              _FeatureHighlight(
                                icon: AppIcons.incidentsFilled,
                                iconColor: AppColors.safetyOrange,
                                iconBackground: colorScheme.secondaryContainer,
                                title: 'Report Hazards Quickly',
                                subtitle:
                                    'Log safety concerns with severity levels, locations, and status tracking.',
                              ),
                              _FeatureHighlight(
                                icon: AppIcons.checklistFilled,
                                iconColor: safety.safe,
                                iconBackground: safety.safeContainer,
                                title: 'Run Daily & Drill Checklists',
                                subtitle:
                                    'Keep inspections and emergency drills organized with clear progress.',
                              ),
                              _FeatureHighlight(
                                icon: AppIcons.guideFilled,
                                iconColor: safety.info,
                                iconBackground: safety.infoContainer,
                                title: 'Access Protocols Offline',
                                subtitle:
                                    'Find step-by-step guides and key emergency contacts whenever needed.',
                              ),
                            ],
                          ),
                        ],
                      ),

                      // Responsive action buttons
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xxl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isWide)
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: onExplore,
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(52),
                                      ),
                                      icon: const Icon(AppIcons.guide),
                                      label: const Text('Explore SchoolSafe'),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: onGetStarted,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.safetyOrange,
                                        foregroundColor: AppColors.white,
                                        minimumSize: const Size.fromHeight(52),
                                      ),
                                      icon: const Icon(
                                        Icons.arrow_forward_rounded,
                                      ),
                                      label: const Text('Get Started'),
                                    ),
                                  ),
                                ],
                              )
                            else ...[
                              FilledButton.icon(
                                onPressed: onGetStarted,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.safetyOrange,
                                  foregroundColor: AppColors.white,
                                  minimumSize: const Size.fromHeight(52),
                                ),
                                icon: const Icon(Icons.arrow_forward_rounded),
                                label: const Text('Get Started'),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              OutlinedButton.icon(
                                onPressed: onExplore,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(52),
                                ),
                                icon: const Icon(AppIcons.guide),
                                label: const Text('Explore SchoolSafe'),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'No account required • Data stays on your device',
                              style: textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FeatureHighlight extends StatelessWidget {
  const _FeatureHighlight({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: AppSpacing.cardPadding,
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
                Text(title, style: textTheme.titleSmall),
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
