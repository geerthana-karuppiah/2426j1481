import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';

/// Reusable SchoolSafe shield emblem using the Navy Blue, Safety Orange,
/// and White brand palette.
class SchoolSafeLogo extends StatelessWidget {
  const SchoolSafeLogo({
    super.key,
    this.size = 88,
    this.onDark = false,
  });

  final double size;

  /// When true, renders high-contrast white/orange styling suited for dark navy surfaces.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.28);
    final shieldSize = size * 0.56;
    final badgeSize = size * 0.28;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: onDark
              ? [AppColors.navyLight, AppColors.navyDark]
              : [AppColors.navy, AppColors.navyLight],
        ),
        border: Border.all(
          color: onDark
              ? AppColors.white.withValues(alpha: 0.18)
              : AppColors.navy.withValues(alpha: 0.08),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: onDark
                ? AppColors.safetyOrange.withValues(alpha: 0.22)
                : AppColors.navy.withValues(alpha: 0.22),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle inner glow ring
          Container(
            width: size * 0.78,
            height: size * 0.78,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.22),
              border: Border.all(
                color: AppColors.safetyOrange.withValues(alpha: 0.32),
                width: 1.2,
              ),
            ),
          ),
          // Shield mark
          Icon(
            AppIcons.shieldFilled,
            size: shieldSize,
            color: AppColors.white,
          ),
          // Inner navy cutout for layered check
          Icon(
            AppIcons.shield,
            size: shieldSize * 0.72,
            color: AppColors.navy,
          ),
          // Safety Orange accent check dot positioned on bottom-right of emblem
          Positioned(
            right: size * 0.12,
            bottom: size * 0.12,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                color: AppColors.safetyOrange,
                shape: BoxShape.circle,
                border: Border.all(
                  color: onDark ? AppColors.navyDark : AppColors.white,
                  width: size * 0.03,
                ),
              ),
              child: Icon(
                Icons.check_rounded,
                size: badgeSize * 0.62,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
