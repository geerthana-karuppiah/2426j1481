import 'package:material_ui/material_ui.dart';

import '../models/user_preferences.dart';
import '../services/preferences_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/safety/school_safe_logo.dart';

/// Responsive Profile & Settings screen featuring user role selection,
/// notification preferences, accessibility options, appearance toggle,
/// and SchoolSafe app information.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.isDarkMode = false,
    this.onToggleTheme,
    this.service = const PreferencesService(),
    this.onPreferencesChanged,
  });

  final bool isDarkMode;
  final VoidCallback? onToggleTheme;
  final PreferencesService service;
  final ValueChanged<UserPreferences>? onPreferencesChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserPreferences _prefs = const UserPreferences();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final loaded = await widget.service.load();
    if (!mounted) return;
    setState(() => _prefs = loaded);
  }

  Future<void> _update(UserPreferences next) async {
    setState(() => _prefs = next);
    widget.onPreferencesChanged?.call(next);
    await widget.service.save(next);
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset preferences?'),
        content: const Text(
          'This restores the default Student role, notification toggles, and accessibility settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.safetyOrange,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final defaults = await widget.service.reset();
    if (!mounted) return;
    setState(() => _prefs = defaults);
    widget.onPreferencesChanged?.call(defaults);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preferences reset to defaults')),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'SchoolSafe',
      applicationVersion: '1.0.0',
      applicationIcon: const SchoolSafeLogo(size: 48),
      children: const [
        Text(
          'SchoolSafe is an offline-first campus safety hub for evacuation plans, emergency checklists, safety guides, and drill practice.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;

    return SafeArea(
      child: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: AppBreakpoints.maxFocusedWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profile & Settings',
                            style: textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Role, alerts, accessibility & app details',
                          style: textTheme.bodyMedium,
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
              const SizedBox(height: AppSpacing.xl),

              // Identity hero card
              Container(
                padding: AppSpacing.cardPaddingLarge,
                decoration: const BoxDecoration(
                  borderRadius: AppRadius.cardLarge,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.navyDark,
                      AppColors.navy,
                      AppColors.navyLight,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    const SchoolSafeLogo(size: 60, onDark: true),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SchoolSafe ${_prefs.role.label}',
                            style: textTheme.titleLarge?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            _prefs.role.description,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.white.withValues(alpha: 0.82),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              StatusBadge(
                                label: 'No Login Required',
                                tone: StatusBadgeTone.accent,
                              ),
                              StatusBadge(
                                label: 'Saved Offline',
                                tone: StatusBadgeTone.safe,
                                icon: AppIcons.checkCircle,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // User Role Selection
              const SectionHeader(
                title: 'User Role',
                subtitle: 'Choose the role that best matches how you use SchoolSafe',
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: UserRole.values
                          .map(
                            (role) => ChoiceChip(
                              avatar: Icon(
                                _roleIcon(role),
                                size: AppIconSize.xs,
                                color: _prefs.role == role
                                    ? colorScheme.onSecondaryContainer
                                    : colorScheme.onSurfaceVariant,
                              ),
                              label: Text(role.label),
                              selected: _prefs.role == role,
                              onSelected: (_) =>
                                  _update(_prefs.copyWith(role: role)),
                            ),
                          )
                          .toList(growable: false),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _roleIcon(_prefs.role),
                          size: AppIconSize.sm,
                          color: AppColors.safetyOrange,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Active role: ${_prefs.role.label} — ${_prefs.role.description}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Appearance toggle
              const SectionHeader(title: 'Appearance'),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                onTap: widget.onToggleTheme,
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
                        widget.isDarkMode
                            ? AppIcons.themeDark
                            : AppIcons.themeLight,
                        color: AppColors.safetyOrange,
                        size: AppIconSize.md,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Dark Mode', style: textTheme.titleSmall),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            widget.isDarkMode
                                ? 'Dark Navy theme active'
                                : 'Clean Light theme active',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: widget.isDarkMode,
                      onChanged: widget.onToggleTheme != null
                          ? (_) => widget.onToggleTheme!()
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Notification preferences
              SectionHeader(
                title: 'Notification Preferences',
                subtitle:
                    '${_prefs.enabledNotificationCount} of 3 alert channels enabled locally',
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingSwitchRow(
                      icon: AppIcons.emergency,
                      iconColor: safety.emergency,
                      iconBg: safety.emergencyContainer,
                      title: 'Emergency Alerts',
                      subtitle: 'Priority banners for urgent campus advisories',
                      value: _prefs.emergencyAlerts,
                      onChanged: (v) =>
                          _update(_prefs.copyWith(emergencyAlerts: v)),
                    ),
                    const Divider(),
                    _SettingSwitchRow(
                      icon: AppIcons.evacuation,
                      iconColor: AppColors.safetyOrange,
                      iconBg: colorScheme.secondaryContainer,
                      title: 'Mock Drill Reminders',
                      subtitle: 'Scheduled reminders for practice evacuations',
                      value: _prefs.drillReminders,
                      onChanged: (v) =>
                          _update(_prefs.copyWith(drillReminders: v)),
                    ),
                    const Divider(),
                    _SettingSwitchRow(
                      icon: AppIcons.checklistFilled,
                      iconColor: safety.safe,
                      iconBg: safety.safeContainer,
                      title: 'Checklist Reminders',
                      subtitle: 'Prompt to complete daily readiness checks',
                      value: _prefs.checklistReminders,
                      onChanged: (v) =>
                          _update(_prefs.copyWith(checklistReminders: v)),
                    ),
                    const Divider(),
                    _SettingSwitchRow(
                      icon: Icons.bedtime_outlined,
                      iconColor: safety.info,
                      iconBg: safety.infoContainer,
                      title: 'Quiet Hours (Non-Urgent)',
                      subtitle: 'Silence routine reminders outside school hours',
                      value: _prefs.quietHoursEnabled,
                      onChanged: (v) =>
                          _update(_prefs.copyWith(quietHoursEnabled: v)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Note: Preferences are stored locally on this device. Live push notifications require a school backend integration.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Accessibility options
              SectionHeader(
                title: 'Accessibility',
                subtitle:
                    '${_prefs.enabledAccessibilityCount} of 4 readability aids enabled',
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingSwitchRow(
                      icon: Icons.text_fields_rounded,
                      iconColor: colorScheme.primary,
                      iconBg: colorScheme.primaryContainer,
                      title: 'Larger Text',
                      subtitle: 'Increase reading scale for emergency steps',
                      value: _prefs.largeText,
                      onChanged: (v) => _update(_prefs.copyWith(largeText: v)),
                    ),
                    const Divider(),
                    _SettingSwitchRow(
                      icon: Icons.contrast_rounded,
                      iconColor: AppColors.safetyOrange,
                      iconBg: colorScheme.secondaryContainer,
                      title: 'High Contrast',
                      subtitle: 'Stronger borders and badge contrast',
                      value: _prefs.highContrast,
                      onChanged: (v) =>
                          _update(_prefs.copyWith(highContrast: v)),
                    ),
                    const Divider(),
                    _SettingSwitchRow(
                      icon: Icons.motion_photos_off_outlined,
                      iconColor: safety.info,
                      iconBg: safety.infoContainer,
                      title: 'Reduce Motion',
                      subtitle: 'Prefer instant transitions over animations',
                      value: _prefs.reduceMotion,
                      onChanged: (v) =>
                          _update(_prefs.copyWith(reduceMotion: v)),
                    ),
                    const Divider(),
                    _SettingSwitchRow(
                      icon: Icons.record_voice_over_outlined,
                      iconColor: safety.safe,
                      iconBg: safety.safeContainer,
                      title: 'Screen-Reader Hints',
                      subtitle: 'Keep descriptive tooltips and labels active',
                      value: _prefs.screenReaderHints,
                      onChanged: (v) =>
                          _update(_prefs.copyWith(screenReaderHints: v)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // App information
              const SectionHeader(
                title: 'App Information',
                subtitle: 'Build metadata, privacy, and local storage details',
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  children: [
                    const _InfoLine(label: 'Application', value: 'SchoolSafe'),
                    const Divider(height: AppSpacing.xl),
                    const _InfoLine(label: 'Version', value: '1.0.0+1'),
                    const Divider(height: AppSpacing.xl),
                    const _InfoLine(
                      label: 'Package ID',
                      value: 'com.example.school_safe (target)',
                    ),
                    const Divider(height: AppSpacing.xl),
                    const _InfoLine(
                      label: 'Data Storage',
                      value: 'Offline-first (SharedPreferences)',
                    ),
                    const Divider(height: AppSpacing.xl),
                    const _InfoLine(
                      label: 'Privacy',
                      value: 'No account • No cloud tracking',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              ResponsiveGrid(
                mobileColumns: 1,
                tabletColumns: 2,
                desktopColumns: 2,
                tabletBreakpoint: 560,
                children: [
                  OutlinedButton.icon(
                    onPressed: _showAboutDialog,
                    icon: const Icon(AppIcons.info, size: AppIconSize.sm),
                    label: const Text('About SchoolSafe'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _confirmReset,
                    icon: const Icon(AppIcons.refresh, size: AppIconSize.sm),
                    label: const Text('Reset Preferences'),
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

IconData _roleIcon(UserRole role) => switch (role) {
      UserRole.student => Icons.school_outlined,
      UserRole.teacher => Icons.co_present_outlined,
      UserRole.staff => Icons.badge_outlined,
      UserRole.parent => Icons.family_restroom_outlined,
      UserRole.administrator => Icons.admin_panel_settings_outlined,
    };

class _SettingSwitchRow extends StatelessWidget {
  const _SettingSwitchRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: AppRadius.input,
              ),
              child: Icon(icon, color: iconColor, size: AppIconSize.sm),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Text(label, style: textTheme.bodyMedium),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(
          value,
          style: textTheme.titleSmall,
          textAlign: TextAlign.end,
        ),
      ],
    );
  }
}
