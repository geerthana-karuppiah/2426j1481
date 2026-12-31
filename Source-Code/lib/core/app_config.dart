/// Centralized application configuration separating environment settings
/// from UI widgets and services.
abstract final class AppConfig {
  static const String appName = 'SchoolSafe';
  static const String appTagline = 'Campus Safety & Emergency Hub';
  static const String appVersion = '1.0.0+1';
  static const String packageId = 'com.example.school_safe';

  /// Toggle to `false` once a verified remote school backend is configured.
  static const bool useSampleData = true;

  /// Placeholder base URL for future REST / GraphQL backend integration.
  /// Leave empty while operating in offline-first mode.
  static const String apiBaseUrl = '';

  static const String sampleDataDisclaimer =
      'Sample data is active for offline demonstration. Replace with verified school details before deployment.';
}
