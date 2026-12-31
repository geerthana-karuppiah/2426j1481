import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_spacing.dart';

/// Current campus emergency posture displayed in [EmergencyBanner].
enum EmergencyStatusLevel { allClear, advisory, emergency }

/// Prominent status banner summarizing current campus emergency status
/// with an optional quick-action button.
class EmergencyBanner extends StatelessWidget {
  const EmergencyBanner({
    super.key,
    required this.level,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final EmergencyStatusLevel level;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final safety = context.safetyColors;

    final (
      List<Color> gradientColors,
      Color accentColor,
      IconData statusIcon,
      String badgeText,
    ) = switch (level) {
      EmergencyStatusLevel.allClear => (
          const [AppColors.navyDark, AppColors.navy, AppColors.navyLight],
          safety.safe,
          AppIcons.safe,
          'ALL CLEAR',
        ),
      EmergencyStatusLevel.advisory => (
          const [Color(0xFF4A2508), AppColors.safetyOrangeDark, AppColors.safetyOrange],
          AppColors.safetyOrangeLight,
          AppIcons.warning,
          'ADVISORY',
        ),
      EmergencyStatusLevel.emergency => (
          const [Color(0xFF5C1111), Color(0xFF991B1B), AppColors.emergencyLight],
          AppColors.white,
          AppIcons.emergency,
          'EMERGENCY',
        ),
    };

    return Container(
      padding: AppSpacing.cardPaddingLarge,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardLarge,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withValues(alpha: 0.24),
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
                  color: AppColors.white.withValues(alpha: 0.14),
                  borderRadius: AppRadius.badge,
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.24),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      badgeText,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.white,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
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
                  statusIcon,
                  color: AppColors.white,
                  size: AppIconSize.md,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            style: textTheme.headlineSmall?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.white.withValues(alpha: 0.84),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: level == EmergencyStatusLevel.allClear
                    ? AppColors.safetyOrange
                    : AppColors.white,
                foregroundColor: level == EmergencyStatusLevel.allClear
                    ? AppColors.white
                    : gradientColors.first,
                minimumSize: const Size(0, 44),
              ),
              icon: Icon(
                level == EmergencyStatusLevel.allClear
                    ? AppIcons.phone
                    : AppIcons.guide,
                size: AppIconSize.sm,
              ),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
