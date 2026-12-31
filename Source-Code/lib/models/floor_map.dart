/// Categories for elements drawn on the sample school floor map.
enum MapElementType {
  classroom('Classroom'),
  exit('Exit'),
  staircase('Staircase'),
  extinguisher('Fire Extinguisher'),
  assembly('Assembly Area'),
  medical('Medical Room');

  const MapElementType(this.label);

  final String label;
}

/// Rectangular zone (room, corridor wing, or assembly area) using normalized
/// coordinates from 0.0 to 1.0 relative to the floor map canvas.
class FloorMapZone {
  const FloorMapZone({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.safetyNote,
  });

  final String id;
  final String label;
  final String subtitle;
  final MapElementType type;
  final double x;
  final double y;
  final double width;
  final double height;
  final String safetyNote;
}

/// Point marker (exit door, fire extinguisher, staircase icon) using normalized
/// coordinates from 0.0 to 1.0 relative to the floor map canvas.
class FloorMapMarker {
  const FloorMapMarker({
    required this.id,
    required this.label,
    required this.shortCode,
    required this.type,
    required this.x,
    required this.y,
    required this.detail,
  });

  final String id;
  final String label;
  final String shortCode;
  final MapElementType type;
  final double x;
  final double y;
  final String detail;
}

/// Point along a dashed evacuation pathway drawn on the sample floor map.
class MapPoint {
  const MapPoint(this.x, this.y);

  final double x;
  final double y;
}

/// Complete sample floor plan for one level of the demonstration school campus.
class SchoolFloorPlan {
  const SchoolFloorPlan({
    required this.floorNumber,
    required this.label,
    required this.title,
    required this.zones,
    required this.markers,
    required this.evacuationPaths,
  });

  final int floorNumber;
  final String label;
  final String title;
  final List<FloorMapZone> zones;
  final List<FloorMapMarker> markers;
  final List<List<MapPoint>> evacuationPaths;

  int countZones(MapElementType type) =>
      zones.where((zone) => zone.type == type).length;

  int countMarkers(MapElementType type) =>
      markers.where((marker) => marker.type == type).length;
}
