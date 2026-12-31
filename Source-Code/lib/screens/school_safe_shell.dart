import 'package:material_ui/material_ui.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';
import 'checklist_screen.dart';
import 'evacuation_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'safety_guides_screen.dart';

/// Root 5-tab SchoolSafe navigation shell with smooth animated transitions
/// and preserved tab state via [IndexedStack].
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
    final safety = context.safetyColors;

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

    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
      ),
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
