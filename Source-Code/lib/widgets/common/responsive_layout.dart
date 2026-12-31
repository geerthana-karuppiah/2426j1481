import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';

/// Standard breakpoints for mobile, tablet, and desktop/web layouts.
abstract final class AppBreakpoints {
  static const double mobile = 600;
  static const double rail = 800;
  static const double tablet = 960;
  static const double desktop = 1120;

  static const double maxFocusedWidth = 820;
  static const double maxContentWidth = 1040;
}

/// Convenience screen-size helpers on [BuildContext].
extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isMobile => screenWidth < AppBreakpoints.mobile;
  bool get isTablet =>
      screenWidth >= AppBreakpoints.mobile && screenWidth < AppBreakpoints.tablet;
  bool get isDesktop => screenWidth >= AppBreakpoints.tablet;
  bool get useNavigationRail => screenWidth >= AppBreakpoints.rail;

  /// Adaptive page padding that scales comfortably from phones to desktop web.
  EdgeInsets get responsivePagePadding {
    final width = screenWidth;
    if (width >= AppBreakpoints.tablet) {
      return const EdgeInsets.fromLTRB(
        AppSpacing.xxxl,
        AppSpacing.xxl,
        AppSpacing.xxxl,
        AppSpacing.xxxl,
      );
    }
    if (width >= AppBreakpoints.mobile) {
      return const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.xl,
        AppSpacing.xxl,
        AppSpacing.xxl,
      );
    }
    return AppSpacing.pagePadding;
  }
}

/// Centers content with a readable max width and adaptive padding on large web screens.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.maxContentWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? context.responsivePagePadding,
          child: child,
        ),
      ),
    );
  }
}

/// Responsive row-based grid that avoids nested shrinkWrap [GridView] overhead
/// and adapts column count smoothly for mobile, tablet, and desktop widths.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 2,
    this.spacing = AppSpacing.md,
    this.runSpacing = AppSpacing.md,
    this.tabletBreakpoint = AppBreakpoints.mobile,
    this.desktopBreakpoint = AppBreakpoints.tablet,
  });

  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double spacing;
  final double runSpacing;
  final double tabletBreakpoint;
  final double desktopBreakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= desktopBreakpoint
            ? desktopColumns
            : (width >= tabletBreakpoint ? tabletColumns : mobileColumns);

        if (columns <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: runSpacing),
                children[i],
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          final rowItems = <Widget>[];
          for (var j = 0; j < columns; j++) {
            final index = i + j;
            if (j > 0) rowItems.add(SizedBox(width: spacing));
            rowItems.add(
              Expanded(
                child: index < children.length
                    ? children[index]
                    : const SizedBox.shrink(),
              ),
            );
          }
          if (rows.isNotEmpty) rows.add(SizedBox(height: runSpacing));
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rowItems,
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
