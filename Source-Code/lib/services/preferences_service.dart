import 'dart:convert';

import '../core/storage_keys.dart';
import '../models/user_preferences.dart';
import 'repositories.dart';
import 'storage_service.dart';

/// Persists [UserPreferences] offline using [StorageService].
class PreferencesService implements PreferencesRepository {
  const PreferencesService({this.storage});

  final StorageService? storage;

  @override
  Future<UserPreferences> load() async {
    final activeStorage = storage ?? await _tryCreateStorage();
    if (activeStorage == null) return const UserPreferences();

    try {
      final raw = await activeStorage.readString(StorageKeys.userPreferences);
      if (raw == null || raw.isEmpty) return const UserPreferences();
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserPreferences.fromJson(map);
    } catch (_) {
      return const UserPreferences();
    }
  }

  @override
  Future<void> save(UserPreferences preferences) async {
    final activeStorage = storage ?? await _tryCreateStorage();
    if (activeStorage == null) return;
    await activeStorage.writeString(
      StorageKeys.userPreferences,
      jsonEncode(preferences.toJson()),
    );
  }

  @override
  Future<UserPreferences> reset() async {
    const defaults = UserPreferences();
    await save(defaults);
    return defaults;
  }

  Future<StorageService?> _tryCreateStorage() async {
    try {
      return await StorageService.create();
    } catch (_) {
      return null;
    }
  }
}
