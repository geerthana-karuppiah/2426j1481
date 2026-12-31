import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Material 3 design system themes for SchoolSafe (Navy Blue, Safety Orange, White).
abstract final class SchoolSafeTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? SchoolSafeColors.dark : SchoolSafeColors.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: isDark ? const Color(0xFF8BB8F0) : AppColors.navy,
      onPrimary: isDark ? AppColors.navyDark : AppColors.white,
      primaryContainer: isDark ? AppColors.navyContainerDark : AppColors.navyContainer,
      onPrimaryContainer: isDark ? AppColors.textPrimaryDark : AppColors.navy,
      secondary: isDark ? AppColors.safetyOrangeLight : AppColors.safetyOrange,
      onSecondary: isDark ? AppColors.navyDark : AppColors.white,
      secondaryContainer:
          isDark ? AppColors.orangeContainerDark : AppColors.orangeContainer,
      onSecondaryContainer:
          isDark ? AppColors.orangeContainer : AppColors.safetyOrangeDark,
      tertiary: isDark ? AppColors.infoDark : AppColors.navyLight,
      onTertiary: isDark ? AppColors.navyDark : AppColors.white,
      error: colors.emergency,
      onError: isDark ? AppColors.navyDark : AppColors.white,
      errorContainer: colors.emergencyContainer,
      onErrorContainer: isDark ? AppColors.emergencyContainerLight : AppColors.emergencyLight,
      surface: isDark ? AppColors.surfaceElevatedDark : AppColors.white,
      onSurface: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      surfaceContainerHighest:
          isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight,
      onSurfaceVariant:
          isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
      outline: colors.border,
      outlineVariant: colors.border.withValues(alpha: 0.6),
      shadow: AppColors.navyDark.withValues(alpha: 0.14),
      scrim: AppColors.navyDark.withValues(alpha: 0.5),
      inverseSurface: isDark ? AppColors.white : AppColors.navy,
      onInverseSurface: isDark ? AppColors.navy : AppColors.white,
      inversePrimary: isDark ? AppColors.navy : const Color(0xFF8BB8F0),
    );

    final textTheme = AppTypography.build(
      primaryColor: colorScheme.onSurface,
      secondaryColor: colorScheme.onSurfaceVariant,
    );

    final scaffoldColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldColor,
      textTheme: textTheme,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: scaffoldColor,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: colors.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: AppSpacing.buttonPadding,
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: AppSpacing.buttonPadding,
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: colors.border, width: 1.2),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: textTheme.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        backgroundColor: colorScheme.secondary,
        foregroundColor: colorScheme.onSecondary,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium,
        labelStyle: textTheme.bodyMedium,
        border: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: colors.emergency),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: colors.emergency, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surface,
        selectedColor: colorScheme.secondaryContainer,
        side: BorderSide(color: colors.border),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.badge),
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.secondaryContainer,
        indicatorShape: const RoundedRectangleBorder(borderRadius: AppRadius.badge),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.secondary, size: AppIconSize.md);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant, size: AppIconSize.md);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelSmall?.copyWith(color: colorScheme.onSurface);
          }
          return textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.surfaceVariantDark : AppColors.navy,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.white),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardLarge,
          side: BorderSide(color: colors.border),
        ),
      ),
    );
  }
}
