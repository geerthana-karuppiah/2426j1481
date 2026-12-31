import 'package:material_ui/material_ui.dart';

import '../../models/floor_map.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_icons.dart';
import '../../theme/app_spacing.dart';

/// Interactive visual blueprint of a sample school floor showing classrooms,
/// exits, staircases, fire extinguishers, evacuation routes, and assembly area.
class SchoolFloorMapView extends StatelessWidget {
  const SchoolFloorMapView({
    super.key,
    required this.floorPlan,
    this.showRoutes = true,
    this.showExits = true,
    this.showStaircases = true,
    this.showExtinguishers = true,
    this.showAssembly = true,
    this.selectedId,
    this.onZoneTap,
    this.onMarkerTap,
    this.transformationController,
  });

  final SchoolFloorPlan floorPlan;
  final bool showRoutes;
  final bool showExits;
  final bool showStaircases;
  final bool showExtinguishers;
  final bool showAssembly;
  final String? selectedId;
  final ValueChanged<FloorMapZone>? onZoneTap;
  final ValueChanged<FloorMapMarker>? onMarkerTap;
  final TransformationController? transformationController;

  bool _isMarkerVisible(FloorMapMarker marker) => switch (marker.type) {
        MapElementType.exit => showExits,
        MapElementType.staircase => showStaircases,
        MapElementType.extinguisher => showExtinguishers,
        MapElementType.assembly => showAssembly,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark ? const Color(0xFF0C1A2D) : const Color(0xFFF3F7FC);
    final gridColor = isDark
        ? AppColors.white.withValues(alpha: 0.05)
        : AppColors.navy.withValues(alpha: 0.06);
    final wallColor = isDark ? const Color(0xFF33527A) : AppColors.navy;
    final corridorColor =
        isDark ? const Color(0xFF152942) : const Color(0xFFE6EEF8);

    return ClipRRect(
      borderRadius: AppRadius.cardLarge,
      child: Container(
        decoration: BoxDecoration(
          color: canvasBg,
          borderRadius: AppRadius.cardLarge,
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: InteractiveViewer(
          transformationController: transformationController,
          minScale: 0.9,
          maxScale: 3.0,
          boundaryMargin: const EdgeInsets.all(24),
          child: AspectRatio(
            aspectRatio: 1.38,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;

                return Stack(
                  children: [
                    // Grid + walls + corridor + dashed evacuation routes
                    CustomPaint(
                      size: Size(w, h),
                      painter: _FloorPlanBackdropPainter(
                        gridColor: gridColor,
                        wallColor: wallColor,
                        corridorColor: corridorColor,
                        showRoutes: showRoutes,
                        paths: floorPlan.evacuationPaths,
                      ),
                    ),

                    // Corridor label
                    Positioned(
                      left: w * 0.12,
                      top: h * 0.398,
                      child: IgnorePointer(
                        child: Text(
                          'CENTRAL EVACUATION CORRIDOR',
                          style: TextStyle(
                            fontSize: (w * 0.015).clamp(8.0, 11.0),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    ),

                    // Rooms, Stair Bays, Medical Room, and Assembly Area
                    for (final zone in floorPlan.zones)
                      if (zone.type != MapElementType.assembly || showAssembly)
                        Positioned(
                          left: w * zone.x,
                          top: h * zone.y,
                          width: w * zone.width,
                          height: h * zone.height,
                          child: _ZoneBox(
                            zone: zone,
                            isDark: isDark,
                            isSelected: selectedId == zone.id,
                            onTap: onZoneTap != null
                                ? () => onZoneTap!(zone)
                                : null,
                          ),
                        ),

                    // Point markers (exits, extinguishers, staircase pins)
                    for (final marker in floorPlan.markers)
                      if (_isMarkerVisible(marker))
                        Positioned(
                          left: w * marker.x - 24,
                          top: h * marker.y - 16,
                          width: 48,
                          height: 32,
                          child: _MarkerPin(
                            marker: marker,
                            isSelected: selectedId == marker.id,
                            onTap: onMarkerTap != null
                                ? () => onMarkerTap!(marker)
                                : null,
                          ),
                        ),

                    // Clear SAMPLE MAP label watermark in top-left corner
                    Positioned(
                      left: 10,
                      top: 8,
                      child: IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warningLight.withValues(alpha: 0.92),
                            borderRadius: AppRadius.badge,
                          ),
                          child: const Text(
                            'SAMPLE MAP — NOT TO SCALE',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Compass indicator in top-right
                    Positioned(
                      right: 12,
                      top: 8,
                      child: IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.navy.withValues(alpha: 0.85),
                            borderRadius: AppRadius.badge,
                          ),
                          child: const Text(
                            'N ▲',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FloorPlanBackdropPainter extends CustomPainter {
  const _FloorPlanBackdropPainter({
    required this.gridColor,
    required this.wallColor,
    required this.corridorColor,
    required this.showRoutes,
    required this.paths,
  });

  final Color gridColor;
  final Color wallColor;
  final Color corridorColor;
  final bool showRoutes;
  final List<List<MapPoint>> paths;

  @override
  void paint(Canvas canvas, Size size) {
    // Blueprint grid
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    const step = 28.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Building outer footprint
    final buildingRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.04,
        size.height * 0.11,
        size.width * 0.92,
        size.height * 0.64,
      ),
      const Radius.circular(10),
    );
    final wallPaint = Paint()
      ..color = wallColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    // Central corridor strip
    final corridorRect = Rect.fromLTWH(
      size.width * 0.042,
      size.height * 0.365,
      size.width * 0.916,
      size.height * 0.13,
    );
    canvas.drawRect(corridorRect, Paint()..color = corridorColor);
    canvas.drawRRect(buildingRect, wallPaint);

    // Evacuation dashed pathways
    if (showRoutes) {
      final routePaint = Paint()
        ..color = AppColors.safetyOrange
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      for (final path in paths) {
        for (var i = 0; i < path.length - 1; i++) {
          final start = Offset(path[i].x * size.width, path[i].y * size.height);
          final end =
              Offset(path[i + 1].x * size.width, path[i + 1].y * size.height);
          _drawDashedLine(canvas, start, end, routePaint);
        }
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const dashLength = 7.0;
    const gapLength = 5.0;
    final vector = p2 - p1;
    final distance = vector.distance;
    if (distance == 0) return;

    final direction = vector / distance;
    double drawn = 0;
    while (drawn < distance) {
      final segmentEnd = (drawn + dashLength).clamp(0.0, distance);
      canvas.drawLine(
        p1 + direction * drawn,
        p1 + direction * segmentEnd,
        paint,
      );
      drawn += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(covariant _FloorPlanBackdropPainter oldDelegate) {
    return oldDelegate.gridColor != gridColor ||
        oldDelegate.wallColor != wallColor ||
        oldDelegate.corridorColor != corridorColor ||
        oldDelegate.showRoutes != showRoutes ||
        oldDelegate.paths != paths;
  }
}

class _ZoneBox extends StatelessWidget {
  const _ZoneBox({
    required this.zone,
    required this.isDark,
    required this.isSelected,
    this.onTap,
  });

  final FloorMapZone zone;
  final bool isDark;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color textColor) = switch (zone.type) {
      MapElementType.classroom => isDark
          ? (
              const Color(0xFF172C47),
              const Color(0xFF3A5B87),
              AppColors.textPrimaryDark,
            )
          : (AppColors.white, const Color(0xFF9EB3CF), AppColors.navy),
      MapElementType.medical => isDark
          ? (
              AppColors.emergencyContainerDark,
              AppColors.emergencyDark,
              AppColors.textPrimaryDark,
            )
          : (
              AppColors.emergencyContainerLight,
              AppColors.emergencyLight,
              const Color(0xFF7F1D1D),
            ),
      MapElementType.staircase => isDark
          ? (
              const Color(0xFF1D3354),
              const Color(0xFF60A5FA),
              AppColors.textPrimaryDark,
            )
          : (
              const Color(0xFFE0ECFF),
              const Color(0xFF1D4ED8),
              const Color(0xFF1E3A8A),
            ),
      MapElementType.assembly => isDark
          ? (
              AppColors.safeContainerDark,
              AppColors.safeDark,
              AppColors.safeDark,
            )
          : (
              AppColors.safeContainerLight,
              AppColors.safeLight,
              const Color(0xFF14532D),
            ),
      _ => (AppColors.white, AppColors.navy, AppColors.navy),
    };

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.safetyOrange : border,
          width: isSelected ? 2.6 : 1.3,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (zone.type == MapElementType.assembly)
                    Icon(
                      AppIcons.evacuation,
                      size: 16,
                      color: textColor,
                    )
                  else if (zone.type == MapElementType.medical)
                    Icon(
                      AppIcons.medical,
                      size: 15,
                      color: textColor,
                    )
                  else if (zone.type == MapElementType.staircase)
                    Icon(
                      Icons.stairs_rounded,
                      size: 15,
                      color: textColor,
                    ),
                  Text(
                    zone.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    zone.subtitle,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      color: textColor.withValues(alpha: 0.78),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MarkerPin extends StatelessWidget {
  const _MarkerPin({
    required this.marker,
    required this.isSelected,
    this.onTap,
  });

  final FloorMapMarker marker;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, IconData icon) = switch (marker.type) {
      MapElementType.exit => (const Color(0xFF15803D), Icons.exit_to_app_rounded),
      MapElementType.extinguisher => (AppColors.emergencyLight, AppIcons.fire),
      MapElementType.staircase => (const Color(0xFF1D4ED8), Icons.stairs_rounded),
      _ => (AppColors.navy, AppIcons.info),
    };

    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.badge,
            border: Border.all(
              color: isSelected ? AppColors.safetyOrange : AppColors.white,
              width: isSelected ? 2.4 : 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.navyDark.withValues(alpha: 0.25),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 11, color: AppColors.white),
                const SizedBox(width: 2),
                Text(
                  marker.shortCode,
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
