import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/safety/school_safe_logo.dart';
import 'checklist_screen.dart';
import 'evacuation_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'safety_guides_screen.dart';

/// Root 5-tab SchoolSafe navigation shell that adapts seamlessly between
/// a bottom [NavigationBar] on mobile and a side [NavigationRail] on wide web/tablet screens.
class SchoolSafeShell extends StatefulWidget {
  const SchoolSafeShell({
    super.key,
    this.initialTab = SchoolSafeTab.home,
    this.isDarkMode = false,
    this.onToggleTheme,
  });

  final SchoolSafeTab initialTab;
  final bool isDarkMode;
  final VoidCallback? onToggleTheme;

  @override
  State<SchoolSafeShell> createState() => _SchoolSafeShellState();
}

class _SchoolSafeShellState extends State<SchoolSafeShell>
    with SingleTickerProviderStateMixin {
  late int _selectedIndex;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTab.index;
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: 1.0,
    );
    _fadeAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _selectTab(SchoolSafeTab tab) {
    final nextIndex = tab.index;
    if (nextIndex == _selectedIndex) return;

    setState(() => _selectedIndex = nextIndex);
    _fadeController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final safety = context.safetyColors;
    final useRail = context.useNavigationRail;
    final extendedRail = context.screenWidth >= AppBreakpoints.desktop;

    final pages = <Widget>[
      HomeScreen(
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        onEmergencyContacts: () => _selectTab(SchoolSafeTab.guides),
        onReportIncident: () => _selectTab(SchoolSafeTab.evacuation),
        onOpenIncidents: () => _selectTab(SchoolSafeTab.evacuation),
        onOpenChecklist: () => _selectTab(SchoolSafeTab.checklist),
        onOpenGuide: () => _selectTab(SchoolSafeTab.guides),
      ),
      EvacuationScreen(
        onOpenGuides: () => _selectTab(SchoolSafeTab.guides),
      ),
      const SafetyGuidesScreen(),
      ChecklistScreen(
        onOpenGuides: () => _selectTab(SchoolSafeTab.guides),
      ),
      ProfileScreen(
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
      ),
    ];

    final content = FadeTransition(
      opacity: _fadeAnimation,
      child: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
    );

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              extended: extendedRail,
              backgroundColor: colorScheme.surface,
              indicatorColor: colorScheme.secondaryContainer,
              selectedIconTheme: IconThemeData(color: colorScheme.secondary),
              unselectedIconTheme:
                  IconThemeData(color: colorScheme.onSurfaceVariant),
              leading: Padding(
                padding: EdgeInsets.fromLTRB(
                  extendedRail ? AppSpacing.md : 0,
                  AppSpacing.lg,
                  extendedRail ? AppSpacing.md : 0,
                  AppSpacing.xl,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SchoolSafeLogo(size: 40),
                    if (extendedRail) ...[
                      const SizedBox(width: AppSpacing.md),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'School',
                              style: TextStyle(color: colorScheme.onSurface),
                            ),
                            const TextSpan(
                              text: 'Safe',
                              style: TextStyle(color: AppColors.safetyOrange),
                            ),
                          ],
                        ),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              onDestinationSelected: (index) {
                _selectTab(SchoolSafeTab.values[index]);
              },
              destinations: SchoolSafeTab.values
                  .map(
                    (tab) => NavigationRailDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.selectedIcon),
                      label: Text(tab.label),
                    ),
                  )
                  .toList(growable: false),
            ),
            VerticalDivider(width: 1, thickness: 1, color: safety.border),
            Expanded(child: content),
          ],
        ),
      );
    }

    return Scaffold(
      body: content,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: safety.border),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          animationDuration: const Duration(milliseconds: 280),
          onDestinationSelected: (index) {
            _selectTab(SchoolSafeTab.values[index]);
          },
          destinations: SchoolSafeTab.values
              .map(
                (tab) => NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.selectedIcon),
                  label: tab.label,
                ),
              )
              .toList(growable: false),
        ),
      ),
    );
  }
}
