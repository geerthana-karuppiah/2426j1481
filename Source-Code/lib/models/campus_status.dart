/// Domain model for the current campus emergency status banner and safety notices
/// shown on the dashboard. Keeping this outside UI makes API updates seamless.
enum CampusAlertLevel { allClear, advisory, emergency }

enum SafetyNoticeTone { accent, emergency, warning, info, safe }

class CampusStatus {
  const CampusStatus({
    required this.level,
    required this.title,
    required this.subtitle,
    required this.updatedAtIso,
    required this.drillStatus,
    this.isSampleData = true,
  });

  final CampusAlertLevel level;
  final String title;
  final String subtitle;
  final String updatedAtIso;
  final String drillStatus;
  final bool isSampleData;

  Map<String, dynamic> toJson() => {
        'level': level.name,
        'title': title,
        'subtitle': subtitle,
        'updatedAtIso': updatedAtIso,
        'drillStatus': drillStatus,
        'isSampleData': isSampleData,
      };

  factory CampusStatus.fromJson(Map<String, dynamic> json) {
    final levelName = json['level'] as String?;
    return CampusStatus(
      level: CampusAlertLevel.values.firstWhere(
        (value) => value.name == levelName,
        orElse: () => CampusAlertLevel.allClear,
      ),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      updatedAtIso: json['updatedAtIso'] as String? ?? '',
      drillStatus: json['drillStatus'] as String? ?? 'Ready',
      isSampleData: json['isSampleData'] as bool? ?? true,
    );
  }
}

class SafetyNotice {
  const SafetyNotice({
    required this.id,
    required this.title,
    required this.description,
    required this.badgeLabel,
    required this.tone,
    required this.iconKey,
    this.targetTab = 'guides',
  });

  final String id;
  final String title;
  final String description;
  final String badgeLabel;
  final SafetyNoticeTone tone;
  final String iconKey;
  final String targetTab;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'badgeLabel': badgeLabel,
        'tone': tone.name,
        'iconKey': iconKey,
        'targetTab': targetTab,
      };

  factory SafetyNotice.fromJson(Map<String, dynamic> json) {
    final toneName = json['tone'] as String?;
    return SafetyNotice(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      badgeLabel: json['badgeLabel'] as String,
      tone: SafetyNoticeTone.values.firstWhere(
        (value) => value.name == toneName,
        orElse: () => SafetyNoticeTone.info,
      ),
      iconKey: json['iconKey'] as String? ?? 'info',
      targetTab: json['targetTab'] as String? ?? 'guides',
    );
  }
}
