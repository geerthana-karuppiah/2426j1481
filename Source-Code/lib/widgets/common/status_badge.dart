import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

enum StatusBadgeTone { neutral, accent, safe, warning, emergency, info }

/// Semantic pill badge for displaying incident severity, status, or category labels.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final StatusBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;

    final (background, foreground) = switch (tone) {
      StatusBadgeTone.neutral => (
          colorScheme.surfaceContainerHighest,
          colorScheme.onSurfaceVariant,
        ),
      StatusBadgeTone.accent => (
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
        ),
      StatusBadgeTone.safe => (safety.safeContainer, safety.safe),
      StatusBadgeTone.warning => (safety.warningContainer, safety.warning),
      StatusBadgeTone.emergency => (safety.emergencyContainer, safety.emergency),
      StatusBadgeTone.info => (safety.infoContainer, safety.info),
    };

    return Container(
      padding: AppSpacing.badgePadding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: foreground, letterSpacing: 0.25),
          ),
        ],
      ),
    );
  }
}
