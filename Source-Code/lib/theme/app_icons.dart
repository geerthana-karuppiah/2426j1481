import 'package:material_ui/material_ui.dart';

/// Centralized rounded Material icons for consistent iconography across SchoolSafe.
abstract final class AppIcons {
  // Brand & Navigation
  static const IconData shield = Icons.shield_outlined;
  static const IconData shieldFilled = Icons.shield_rounded;
  static const IconData home = Icons.home_outlined;
  static const IconData homeFilled = Icons.home_rounded;
  static const IconData incidents = Icons.report_problem_outlined;
  static const IconData incidentsFilled = Icons.report_problem_rounded;
  static const IconData checklist = Icons.fact_check_outlined;
  static const IconData checklistFilled = Icons.fact_check_rounded;
  static const IconData guide = Icons.menu_book_outlined;
  static const IconData guideFilled = Icons.menu_book_rounded;

  // Safety & Emergency
  static const IconData emergency = Icons.emergency_rounded;
  static const IconData phone = Icons.call_rounded;
  static const IconData contacts = Icons.contact_phone_outlined;
  static const IconData location = Icons.location_on_outlined;
  static const IconData medical = Icons.medical_services_outlined;
  static const IconData fire = Icons.local_fire_department_outlined;
  static const IconData evacuation = Icons.directions_run_rounded;
  static const IconData security = Icons.security_rounded;

  // Status & Feedback
  static const IconData safe = Icons.verified_user_outlined;
  static const IconData checkCircle = Icons.check_circle_rounded;
  static const IconData warning = Icons.warning_amber_rounded;
  static const IconData error = Icons.error_outline_rounded;
  static const IconData info = Icons.info_outline_rounded;
  static const IconData clock = Icons.schedule_rounded;

  // Common Actions
  static const IconData add = Icons.add_rounded;
  static const IconData edit = Icons.edit_outlined;
  static const IconData delete = Icons.delete_outline_rounded;
  static const IconData filter = Icons.filter_list_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData refresh = Icons.refresh_rounded;
  static const IconData chevronRight = Icons.chevron_right_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData themeLight = Icons.light_mode_outlined;
  static const IconData themeDark = Icons.dark_mode_outlined;
}
