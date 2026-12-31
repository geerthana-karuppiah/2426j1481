import 'package:material_ui/material_ui.dart';

/// Core color palette for the SchoolSafe design system.
///
/// Primary brand identity: Navy Blue, Safety Orange, and White.
abstract final class AppColors {
  // Brand — Navy Blue
  static const navy = Color(0xFF0B1F3A);
  static const navyLight = Color(0xFF16355E);
  static const navyDark = Color(0xFF061224);
  static const navyContainer = Color(0xFFE3EAF4);
  static const navyContainerDark = Color(0xFF1B3558);

  // Accent — Safety Orange
  static const safetyOrange = Color(0xFFFF6B00);
  static const safetyOrangeDark = Color(0xFFD95800);
  static const safetyOrangeLight = Color(0xFFFF8C38);
  static const orangeContainer = Color(0xFFFFEDE0);
  static const orangeContainerDark = Color(0xFF4A2508);

  // Neutrals — Light
  static const white = Color(0xFFFFFFFF);
  static const surfaceLight = Color(0xFFF6F8FB);
  static const surfaceVariantLight = Color(0xFFEDF1F7);
  static const borderLight = Color(0xFFDCE3ED);
  static const textPrimaryLight = Color(0xFF0B1F3A);
  static const textSecondaryLight = Color(0xFF526176);

  // Neutrals — Dark
  static const surfaceDark = Color(0xFF081220);
  static const surfaceElevatedDark = Color(0xFF102036);
  static const surfaceVariantDark = Color(0xFF172A44);
  static const borderDark = Color(0xFF233956);
  static const textPrimaryDark = Color(0xFFF2F6FA);
  static const textSecondaryDark = Color(0xFFA4B3C8);

  // Semantic — Light
  static const safeLight = Color(0xFF15803D);
  static const safeContainerLight = Color(0xFFE6F6EC);
  static const warningLight = Color(0xFFB45309);
  static const warningContainerLight = Color(0xFFFEF3C7);
  static const emergencyLight = Color(0xFFDC2626);
  static const emergencyContainerLight = Color(0xFFFEE2E2);
  static const infoLight = Color(0xFF1D4ED8);
  static const infoContainerLight = Color(0xFFE0ECFF);

  // Semantic — Dark
  static const safeDark = Color(0xFF4ADE80);
  static const safeContainerDark = Color(0xFF0E2F1E);
  static const warningDark = Color(0xFFFBBF24);
  static const warningContainerDark = Color(0xFF3A2808);
  static const emergencyDark = Color(0xFFF87171);
  static const emergencyContainerDark = Color(0xFF421414);
  static const infoDark = Color(0xFF60A5FA);
  static const infoContainerDark = Color(0xFF10294D);
}

/// Semantic safety colors exposed via [ThemeExtension] for light and dark modes.
@immutable
class SchoolSafeColors extends ThemeExtension<SchoolSafeColors> {
  const SchoolSafeColors({
    required this.safe,
    required this.safeContainer,
    required this.warning,
    required this.warningContainer,
    required this.emergency,
    required this.emergencyContainer,
    required this.info,
    required this.infoContainer,
    required this.border,
  });

  final Color safe;
  final Color safeContainer;
  final Color warning;
  final Color warningContainer;
  final Color emergency;
  final Color emergencyContainer;
  final Color info;
  final Color infoContainer;
  final Color border;

  static const light = SchoolSafeColors(
    safe: AppColors.safeLight,
    safeContainer: AppColors.safeContainerLight,
    warning: AppColors.warningLight,
    warningContainer: AppColors.warningContainerLight,
    emergency: AppColors.emergencyLight,
    emergencyContainer: AppColors.emergencyContainerLight,
    info: AppColors.infoLight,
    infoContainer: AppColors.infoContainerLight,
    border: AppColors.borderLight,
  );

  static const dark = SchoolSafeColors(
    safe: AppColors.safeDark,
    safeContainer: AppColors.safeContainerDark,
    warning: AppColors.warningDark,
    warningContainer: AppColors.warningContainerDark,
    emergency: AppColors.emergencyDark,
    emergencyContainer: AppColors.emergencyContainerDark,
    info: AppColors.infoDark,
    infoContainer: AppColors.infoContainerDark,
    border: AppColors.borderDark,
  );

  @override
  SchoolSafeColors copyWith({
    Color? safe,
    Color? safeContainer,
    Color? warning,
    Color? warningContainer,
    Color? emergency,
    Color? emergencyContainer,
    Color? info,
    Color? infoContainer,
    Color? border,
  }) {
    return SchoolSafeColors(
      safe: safe ?? this.safe,
      safeContainer: safeContainer ?? this.safeContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      emergency: emergency ?? this.emergency,
      emergencyContainer: emergencyContainer ?? this.emergencyContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      border: border ?? this.border,
    );
  }

  @override
  SchoolSafeColors lerp(covariant ThemeExtension<SchoolSafeColors>? other, double t) {
    if (other is! SchoolSafeColors) return this;
    return SchoolSafeColors(
      safe: Color.lerp(safe, other.safe, t)!,
      safeContainer: Color.lerp(safeContainer, other.safeContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      emergency: Color.lerp(emergency, other.emergency, t)!,
      emergencyContainer: Color.lerp(emergencyContainer, other.emergencyContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.info, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

/// Convenience accessor for semantic safety colors from any widget context.
extension SchoolSafeColorsContext on BuildContext {
  SchoolSafeColors get safetyColors {
    final theme = Theme.of(this);
    return theme.extension<SchoolSafeColors>() ??
        (theme.brightness == Brightness.dark
            ? SchoolSafeColors.dark
            : SchoolSafeColors.light);
  }
}
