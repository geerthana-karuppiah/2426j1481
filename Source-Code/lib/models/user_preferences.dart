/// Local campus role chosen to tailor SchoolSafe guidance and reminders.
enum UserRole {
  student(
    'Student',
    'Quick access to evacuation exits, safety guides, and drill steps.',
  ),
  teacher(
    'Teacher',
    'Focus on classroom rosters, drill checklists, and student headcounts.',
  ),
  staff(
    'Staff / Warden',
    'Supports corridor sweeps, floor maps, and safety inspections.',
  ),
  parent(
    'Parent / Guardian',
    'View emergency contacts, assembly zones, and school safety protocols.',
  ),
  administrator(
    'Administrator',
    'Oversees campus readiness, mock drill summaries, and emergency plans.',
  );

  const UserRole(this.label, this.description);

  final String label;
  final String description;
}

/// Offline-persisted user role, notification, and accessibility preferences.
class UserPreferences {
  const UserPreferences({
    this.role = UserRole.student,
    this.emergencyAlerts = true,
    this.drillReminders = true,
    this.checklistReminders = false,
    this.quietHoursEnabled = false,
    this.largeText = false,
    this.highContrast = false,
    this.reduceMotion = false,
    this.screenReaderHints = true,
  });

  final UserRole role;
  final bool emergencyAlerts;
  final bool drillReminders;
  final bool checklistReminders;
  final bool quietHoursEnabled;
  final bool largeText;
  final bool highContrast;
  final bool reduceMotion;
  final bool screenReaderHints;

  int get enabledNotificationCount => [
        emergencyAlerts,
        drillReminders,
        checklistReminders,
      ].where((enabled) => enabled).length;

  int get enabledAccessibilityCount => [
        largeText,
        highContrast,
        reduceMotion,
        screenReaderHints,
      ].where((enabled) => enabled).length;

  UserPreferences copyWith({
    UserRole? role,
    bool? emergencyAlerts,
    bool? drillReminders,
    bool? checklistReminders,
    bool? quietHoursEnabled,
    bool? largeText,
    bool? highContrast,
    bool? reduceMotion,
    bool? screenReaderHints,
  }) {
    return UserPreferences(
      role: role ?? this.role,
      emergencyAlerts: emergencyAlerts ?? this.emergencyAlerts,
      drillReminders: drillReminders ?? this.drillReminders,
      checklistReminders: checklistReminders ?? this.checklistReminders,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      largeText: largeText ?? this.largeText,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      screenReaderHints: screenReaderHints ?? this.screenReaderHints,
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role.name,
        'emergencyAlerts': emergencyAlerts,
        'drillReminders': drillReminders,
        'checklistReminders': checklistReminders,
        'quietHoursEnabled': quietHoursEnabled,
        'largeText': largeText,
        'highContrast': highContrast,
        'reduceMotion': reduceMotion,
        'screenReaderHints': screenReaderHints,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    final roleName = json['role'] as String?;
    return UserPreferences(
      role: UserRole.values.firstWhere(
        (value) => value.name == roleName,
        orElse: () => UserRole.student,
      ),
      emergencyAlerts: json['emergencyAlerts'] as bool? ?? true,
      drillReminders: json['drillReminders'] as bool? ?? true,
      checklistReminders: json['checklistReminders'] as bool? ?? false,
      quietHoursEnabled: json['quietHoursEnabled'] as bool? ?? false,
      largeText: json['largeText'] as bool? ?? false,
      highContrast: json['highContrast'] as bool? ?? false,
      reduceMotion: json['reduceMotion'] as bool? ?? false,
      screenReaderHints: json['screenReaderHints'] as bool? ?? true,
    );
  }
}
