import '../models/campus_status.dart';

/// Sample dashboard status and safety notices kept cleanly separate from UI.
///
/// Replace or override via a remote [CampusStatusRepository] when connecting
/// SchoolSafe to a live school backend.
abstract final class SampleCampusData {
  static const CampusStatus defaultStatus = CampusStatus(
    level: CampusAlertLevel.allClear,
    title: 'Campus is operating safely',
    subtitle:
        'No active emergency alerts. Local safety protocols and contacts are ready offline.',
    updatedAtIso: '2026-12-31T08:00:00',
    drillStatus: 'Ready',
  );

  static const List<SafetyNotice> importantNotices = [
    SafetyNotice(
      id: 'notice_assembly',
      title: 'Primary Assembly Point',
      description:
          'North Playground (near Main Gate). Use the nearest marked exit during evacuation.',
      badgeLabel: 'Evacuation',
      tone: SafetyNoticeTone.accent,
      iconKey: 'evacuation',
      targetTab: 'evacuation',
    ),
    SafetyNotice(
      id: 'notice_medical',
      title: 'First-Aid & Medical Room',
      description:
          'Located on the Ground Floor, Block A beside the school reception desk.',
      badgeLabel: 'Medical',
      tone: SafetyNoticeTone.emergency,
      iconKey: 'medical',
      targetTab: 'contacts',
    ),
    SafetyNotice(
      id: 'notice_fire',
      title: 'Fire Safety Reminder',
      description:
          'Keep corridors, stairwells, and extinguisher stations clear at all times.',
      badgeLabel: 'Reminder',
      tone: SafetyNoticeTone.warning,
      iconKey: 'fire',
      targetTab: 'checklist',
    ),
    SafetyNotice(
      id: 'notice_offline',
      title: 'Offline Ready Notice',
      description:
          'Safety guides and saved data stay available locally without mobile data or Wi-Fi.',
      badgeLabel: 'Offline',
      tone: SafetyNoticeTone.info,
      iconKey: 'info',
      targetTab: 'guides',
    ),
  ];
}
