import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin key-value JSON wrapper over [SharedPreferences] with an optional
/// in-memory backend for fast, isolated unit testing.
class StorageService {
  StorageService._({SharedPreferences? prefs, Map<String, Object>? memory})
      : _prefs = prefs,
        _memory = memory;

  final SharedPreferences? _prefs;
  final Map<String, Object>? _memory;

  /// Creates a persistent service backed by [SharedPreferences].
  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs: prefs);
  }

  /// Creates an ephemeral in-memory service suited for tests and previews.
  factory StorageService.memory([Map<String, Object>? seed]) {
    return StorageService._(
      memory: seed == null ? <String, Object>{} : Map<String, Object>.from(seed),
    );
  }

  Future<List<String>> readStringList(String key) async {
    if (_memory != null) {
      final value = _memory[key];
      if (value is List<String>) return List<String>.from(value);
      return const [];
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return List<String>.from(prefs.getStringList(key) ?? const []);
  }

  Future<void> writeStringList(String key, List<String> value) async {
    if (_memory != null) {
      _memory[key] = List<String>.from(value);
      return;
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setStringList(key, value);
  }

  Future<String?> readString(String key) async {
    if (_memory != null) {
      final value = _memory[key];
      return value is String ? value : null;
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> writeString(String key, String value) async {
    if (_memory != null) {
      _memory[key] = value;
      return;
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<List<Map<String, dynamic>>> readJsonList(String key) async {
    final raw = await readString(key);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => Map<String, dynamic>.from(entry as Map))
        .toList(growable: false);
  }

  Future<void> writeJsonList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    await writeString(key, jsonEncode(items));
  }
}
