import 'package:material_ui/material_ui.dart';

import '../theme/app_icons.dart';

/// Top-level bottom navigation destinations for SchoolSafe.
enum SchoolSafeTab {
  home(
    label: 'Home',
    icon: AppIcons.home,
    selectedIcon: AppIcons.homeFilled,
  ),
  evacuation(
    label: 'Evacuation',
    icon: AppIcons.evacuation,
    selectedIcon: AppIcons.evacuation,
  ),
  guides(
    label: 'Guides',
    icon: AppIcons.guide,
    selectedIcon: AppIcons.guideFilled,
  ),
  checklist(
    label: 'Checklist',
    icon: AppIcons.checklist,
    selectedIcon: AppIcons.checklistFilled,
  ),
  profile(
    label: 'Profile',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
  );

  const SchoolSafeTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Centralized route name constants for SchoolSafe navigation.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const shell = '/app';
}
