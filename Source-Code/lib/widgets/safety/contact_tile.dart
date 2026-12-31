import 'package:material_ui/material_ui.dart';

import '../../models/emergency_contact.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_spacing.dart';
import '../common/app_card.dart';
import '../common/status_badge.dart';

/// Reusable rounded contact card with semantic icon, phone number,
/// clear sample indicator, and copy/details actions.
class ContactTile extends StatelessWidget {
  const ContactTile({
    super.key,
    required this.contact,
    this.onCopy,
    this.onCallPreview,
  });

  final EmergencyContact contact;
  final VoidCallback? onCopy;
  final VoidCallback? onCallPreview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;

    final (IconData icon, Color iconColor, Color iconBg, StatusBadgeTone tone) =
        switch (contact.category) {
      ContactCategory.police => (
          AppIcons.security,
          safety.info,
          safety.infoContainer,
          StatusBadgeTone.info,
        ),
      ContactCategory.fire => (
          AppIcons.fire,
          AppColors.safetyOrange,
          colorScheme.secondaryContainer,
          StatusBadgeTone.accent,
        ),
      ContactCategory.ambulance => (
          AppIcons.medical,
          safety.emergency,
          safety.emergencyContainer,
          StatusBadgeTone.emergency,
        ),
      ContactCategory.administration => (
          AppIcons.shieldFilled,
          colorScheme.primary,
          colorScheme.primaryContainer,
          StatusBadgeTone.neutral,
        ),
      ContactCategory.teacher => (
          Icons.school_outlined,
          safety.safe,
          safety.safeContainer,
          StatusBadgeTone.safe,
        ),
    };

    return AppCard(
      onTap: onCallPreview,
      borderColor:
          contact.isPrimary ? iconColor.withValues(alpha: 0.35) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: AppRadius.input,
                ),
                child: Icon(icon, color: iconColor, size: AppIconSize.md),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.name, style: textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(contact.role, style: textTheme.bodySmall),
                  ],
                ),
              ),
              StatusBadge(label: contact.category.label, tone: tone),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.clock,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(contact.availability, style: textTheme.bodySmall),
                ],
              ),
              if (contact.location != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.location,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(contact.location!, style: textTheme.bodySmall),
                  ],
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.phone,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    if (contact.isSample)
                      Text(
                        'Sample placeholder number',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              if (onCopy != null)
                IconButton(
                  tooltip: 'Copy number',
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded, size: AppIconSize.sm),
                ),
              if (onCallPreview != null)
                FilledButton.icon(
                  onPressed: onCallPreview,
                  style: FilledButton.styleFrom(
                    backgroundColor: contact.isPrimary
                        ? AppColors.safetyOrange
                        : colorScheme.primary,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                  ),
                  icon: const Icon(AppIcons.phone, size: 16),
                  label: const Text('Call'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
