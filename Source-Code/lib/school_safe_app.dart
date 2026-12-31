import 'package:material_ui/material_ui.dart';

import 'core/app_config.dart';
import 'providers/app_state_controller.dart';
import 'screens/school_safe_shell.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/school_safe_theme.dart';

/// Root SchoolSafe application applying persisted theme mode, accessibility
/// preferences, local checklist progress, and smooth startup navigation.
class SchoolSafeApp extends StatefulWidget {
  const SchoolSafeApp({
    super.key,
    required this.controller,
    this.skipSplash = false,
  });

  final AppStateController controller;
  final bool skipSplash;

  @override
  State<SchoolSafeApp> createState() => _SchoolSafeAppState();
}

class _SchoolSafeAppState extends State<SchoolSafeApp> {
  bool _splashFinished = false;

  @override
  void initState() {
    super.initState();
    _splashFinished = widget.skipSplash;
  }

  Widget _buildActiveHome() {
    final controller = widget.controller;

    if (!_splashFinished) {
      return SplashScreen(
        displayDuration: controller.preferences.reduceMotion
            ? const Duration(milliseconds: 600)
            : const Duration(milliseconds: 1900),
        onComplete: () {
          if (mounted) setState(() => _splashFinished = true);
        },
      );
    }

    if (!controller.onboardingComplete) {
      return WelcomeScreen(
        onGetStarted: controller.markOnboardingComplete,
        onExplore: controller.markOnboardingComplete,
      );
    }

    return SchoolSafeShell(
      isDarkMode: controller.isDarkMode,
      onToggleTheme: controller.toggleTheme,
      checklistCompleted: controller.checklistCompleted,
      checklistTotal: controller.checklistTotal,
      onChecklistProgressChanged: controller.updateChecklistProgress,
      onPreferencesChanged: controller.updatePreferences,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final textScale = controller.preferences.largeText ? 1.15 : 1.0;

        return MaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: SchoolSafeTheme.light,
          darkTheme: SchoolSafeTheme.dark,
          themeMode: controller.themeMode,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AnimatedSwitcher(
            duration: controller.preferences.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 360),
            child: KeyedSubtree(
              key: ValueKey(
                '${_splashFinished}_${controller.onboardingComplete}',
              ),
              child: _buildActiveHome(),
            ),
          ),
        );
      },
    );
  }
}
