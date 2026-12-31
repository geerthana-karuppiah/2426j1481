import 'package:material_ui/material_ui.dart';

/// Consistent 4-point spacing scale for layout, padding, and gaps.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double section = 40;

  static const EdgeInsets pagePadding = EdgeInsets.fromLTRB(xl, lg, xl, xxl);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets cardPaddingLarge = EdgeInsets.all(xl);
  static const EdgeInsets badgePadding = EdgeInsets.symmetric(horizontal: 10, vertical: 4);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: xl, vertical: 14);
}

/// Standardized corner radii for rounded cards, controls, and pills.
abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius badge = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius cardLarge = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius sheet = BorderRadius.vertical(top: Radius.circular(xl));
}

/// Consistent icon sizes across navigation, cards, and empty states.
abstract final class AppIconSize {
  static const double xs = 16;
  static const double sm = 18;
  static const double md = 22;
  static const double lg = 26;
  static const double xl = 36;
}
