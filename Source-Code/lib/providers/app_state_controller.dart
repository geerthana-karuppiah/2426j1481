import 'package:material_ui/material_ui.dart';

import '../core/storage_keys.dart';
import '../models/user_preferences.dart';
import '../services/app_repositories.dart';
import '../services/checklist_service.dart';
import '../services/preferences_service.dart';
import '../services/storage_service.dart';

/// App-wide state controller built with Flutter's native [ChangeNotifier].
///
/// Hydrates and persists checklist progress, user preferences, theme mode,
/// and onboarding state locally via [StorageService] so they survive restarts.
class AppStateController extends ChangeNotifier {
  AppStateController({
    StorageService? storage,
    AppRepositories? repositories,
  })  : _storage = storage,
        repositories = repositories ?? AppRepositories.offline(storage: storage);

  final StorageService? _storage;
  final AppRepositories repositories;

  bool _isReady = false;
  bool get isReady => _isReady;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  UserPreferences _preferences = const UserPreferences();
  UserPreferences get preferences => _preferences;

  bool _onboardingComplete = false;
  bool get onboardingComplete => _onboardingComplete;

  int _checklistCompleted = 0;
  int get checklistCompleted => _checklistCompleted;

  int _checklistTotal = 12;
  int get checklistTotal => _checklistTotal;

  /// Restores persisted theme, preferences, onboarding flag, and checklist counts.
  Future<void> hydrate() async {
    final storage = _storage ?? await _tryCreateStorage();

    // Load user preferences
    final prefRepo = storage != null && repositories.preferences is PreferencesService
        ? PreferencesService(storage: storage)
        : repositories.preferences;
    _preferences = await prefRepo.load();

    // Load checklist progress counts
    final checklistRepo =
        storage != null && repositories.checklist is ChecklistService
            ? ChecklistService(storage: storage)
            : repositories.checklist;
    final items = await checklistRepo.loadItems();
    _checklistTotal = items.length;
    _checklistCompleted = items.where((item) => item.isCompleted).length;

    // Load saved theme & onboarding state
    if (storage != null) {
      final savedTheme = await storage.readString(StorageKeys.themeMode);
      if (savedTheme == 'dark') {
        _themeMode = ThemeMode.dark;
      } else if (savedTheme == 'light') {
        _themeMode = ThemeMode.light;
      }

      final savedOnboarding =
          await storage.readString(StorageKeys.onboardingComplete);
      _onboardingComplete = savedOnboarding == 'true';
    }

    _isReady = true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();

    final storage = _storage ?? await _tryCreateStorage();
    if (storage != null) {
      await storage.writeString(
        StorageKeys.themeMode,
        isDarkMode ? 'dark' : 'light',
      );
    }
  }

  Future<void> updatePreferences(UserPreferences next) async {
    _preferences = next;
    notifyListeners();
    await repositories.preferences.save(next);
  }

  void updateChecklistProgress(int completed, int total) {
    if (_checklistCompleted == completed && _checklistTotal == total) return;
    _checklistCompleted = completed;
    _checklistTotal = total;
    notifyListeners();
  }

  Future<void> markOnboardingComplete() async {
    if (_onboardingComplete) return;
    _onboardingComplete = true;
    notifyListeners();

    final storage = _storage ?? await _tryCreateStorage();
    if (storage != null) {
      await storage.writeString(StorageKeys.onboardingComplete, 'true');
    }
  }

  Future<StorageService?> _tryCreateStorage() async {
    try {
      return await StorageService.create();
    } catch (_) {
      return null;
    }
  }
}
