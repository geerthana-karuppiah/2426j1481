import 'package:material_ui/material_ui.dart';

import '../../models/safety_lesson.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_spacing.dart';

/// Vector-style layered illustration banner for [SafetyLesson] cards and headers.
/// Built purely with Flutter shapes and rounded Material icons (zero image assets).
class LessonIllustration extends StatelessWidget {
  const LessonIllustration({
    super.key,
    required this.type,
    this.height = 112,
    this.borderRadius = AppRadius.card,
  });

  final LessonIllustrationType type;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final (
      List<Color> gradient,
      Color accent,
      IconData mainIcon,
      IconData secondaryIcon,
    ) = switch (type) {
      LessonIllustrationType.backpack => (
          const [AppColors.navyDark, AppColors.navyLight],
          AppColors.safetyOrange,
          Icons.backpack_rounded,
          AppIcons.checkCircle,
        ),
      LessonIllustrationType.exitSign => (
          const [Color(0xFF0E3D2A), Color(0xFF15803D)],
          const Color(0xFF86EFAC),
          AppIcons.evacuation,
          Icons.arrow_forward_rounded,
        ),
      LessonIllustrationType.firstAid => (
          const [Color(0xFF6B1414), Color(0xFFB91C1C)],
          AppColors.white,
          AppIcons.medical,
          Icons.favorite_rounded,
        ),
      LessonIllustrationType.bus => (
          const [Color(0xFF4A2508), AppColors.safetyOrangeDark],
          AppColors.safetyOrangeLight,
          Icons.directions_bus_rounded,
          Icons.traffic_rounded,
        ),
      LessonIllustrationType.lock => (
          const [Color(0xFF0F2B5B), Color(0xFF1D4ED8)],
          const Color(0xFF93C5FD),
          Icons.lock_outline_rounded,
          AppIcons.shieldFilled,
        ),
      LessonIllustrationType.buddy => (
          const [AppColors.navy, Color(0xFF284F82)],
          AppColors.safetyOrangeLight,
          Icons.groups_rounded,
          AppIcons.safe,
        ),
      LessonIllustrationType.hydration => (
          const [Color(0xFF0B3A4D), Color(0xFF0284C7)],
          const Color(0xFFBAE6FD),
          Icons.water_drop_rounded,
          Icons.wb_sunny_rounded,
        ),
      LessonIllustrationType.alert => (
          const [Color(0xFF4B2B05), Color(0xFFB45309)],
          const Color(0xFFFDE68A),
          AppIcons.warning,
          AppIcons.info,
        ),
    };

    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft geometric background rings
          Positioned(
            right: -28,
            top: -24,
            child: Container(
              width: height * 0.95,
              height: height * 0.95,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.16),
              ),
            ),
          ),
          Positioned(
            left: -24,
            bottom: -30,
            child: Container(
              width: height * 0.85,
              height: height * 0.85,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          // Secondary decorative icon badge
          Positioned(
            right: 20,
            bottom: 14,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.16),
                borderRadius: AppRadius.input,
              ),
              child: Icon(secondaryIcon, color: accent, size: AppIconSize.xs),
            ),
          ),
          // Center emblem
          Container(
            width: height * 0.56,
            height: height * 0.56,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.14),
              borderRadius: AppRadius.cardLarge,
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.25),
                width: 1.4,
              ),
            ),
            child: Icon(
              mainIcon,
              size: height * 0.3,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}
