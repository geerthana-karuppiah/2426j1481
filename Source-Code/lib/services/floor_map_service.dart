import '../models/floor_map.dart';
import 'repositories.dart';

/// Provides clearly labeled sample floor plans for SchoolSafe demos.
///
/// Replace these schematic layouts with verified architectural floor plans
/// and exact equipment locations before real-world deployment.
class FloorMapService implements FloorMapRepository {
  const FloorMapService();

  @override
  Future<List<SchoolFloorPlan>> fetchFloorPlans() async => getSampleFloorPlans();

  List<SchoolFloorPlan> getSampleFloorPlans() {
    return const [
      SchoolFloorPlan(
        floorNumber: 0,
        label: 'Ground Floor',
        title: 'Block A — Ground Floor (Sample)',
        zones: [
          // Top row classrooms & library
          FloorMapZone(
            id: 'rm_101',
            label: 'Room 101',
            subtitle: 'Grade 6A',
            type: MapElementType.classroom,
            x: 0.06,
            y: 0.14,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Exit into the central corridor and head north toward Main Exit or West Staircase.',
          ),
          FloorMapZone(
            id: 'rm_102',
            label: 'Room 102',
            subtitle: 'Grade 6B',
            type: MapElementType.classroom,
            x: 0.32,
            y: 0.14,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Nearest exit is Main Gate Exit directly across the north corridor.',
          ),
          FloorMapZone(
            id: 'rm_103',
            label: 'Library',
            subtitle: 'Reading Hall',
            type: MapElementType.classroom,
            x: 0.58,
            y: 0.14,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Use the East Side Exit through the central hallway. Keep aisles free of carts.',
          ),
          // Bottom row rooms
          FloorMapZone(
            id: 'rm_104',
            label: 'Room 103',
            subtitle: 'Grade 7A',
            type: MapElementType.classroom,
            x: 0.06,
            y: 0.50,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Follow green floor markers west to the West Garden Exit during evacuation.',
          ),
          FloorMapZone(
            id: 'rm_med',
            label: 'Medical Room',
            subtitle: 'First Aid',
            type: MapElementType.medical,
            x: 0.32,
            y: 0.50,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'First-aid station stocked with emergency kits. Located beside Main Reception.',
          ),
          FloorMapZone(
            id: 'rm_lab',
            label: 'Science Lab',
            subtitle: 'Lab 1',
            type: MapElementType.classroom,
            x: 0.58,
            y: 0.50,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Shut off burners and valves before exiting. Use FE-3 for minor lab fires if trained.',
          ),
          // Outdoor Assembly Area
          FloorMapZone(
            id: 'zone_assembly',
            label: 'Assembly Area',
            subtitle: 'North Playground (Sample)',
            type: MapElementType.assembly,
            x: 0.06,
            y: 0.79,
            width: 0.76,
            height: 0.16,
            safetyNote:
                'Primary outdoor gathering zone after evacuation. Line up by class for headcount.',
          ),
          // Stairwell bays (right side)
          FloorMapZone(
            id: 'stair_west_bay',
            label: 'Stair A',
            subtitle: 'West',
            type: MapElementType.staircase,
            x: 0.85,
            y: 0.14,
            width: 0.10,
            height: 0.22,
            safetyNote:
                'Primary enclosed staircase connecting First Floor to Ground Floor.',
          ),
          FloorMapZone(
            id: 'stair_east_bay',
            label: 'Stair B',
            subtitle: 'East',
            type: MapElementType.staircase,
            x: 0.85,
            y: 0.50,
            width: 0.10,
            height: 0.22,
            safetyNote:
                'Secondary emergency staircase leading directly toward the Assembly Area.',
          ),
        ],
        markers: [
          FloorMapMarker(
            id: 'exit_main',
            label: 'Main Gate Exit',
            shortCode: 'EXIT 1',
            type: MapElementType.exit,
            x: 0.44,
            y: 0.75,
            detail: 'Primary wide double-door exit opening to North Playground.',
          ),
          FloorMapMarker(
            id: 'exit_west',
            label: 'West Garden Exit',
            shortCode: 'EXIT 2',
            type: MapElementType.exit,
            x: 0.05,
            y: 0.43,
            detail: 'Secondary exit door at west end of the central corridor.',
          ),
          FloorMapMarker(
            id: 'exit_east',
            label: 'East Courtyard Exit',
            shortCode: 'EXIT 3',
            type: MapElementType.exit,
            x: 0.95,
            y: 0.43,
            detail: 'Emergency side exit near Stair B leading outside.',
          ),
          FloorMapMarker(
            id: 'fe_1',
            label: 'Fire Extinguisher FE-1',
            shortCode: 'FE-1',
            type: MapElementType.extinguisher,
            x: 0.18,
            y: 0.43,
            detail: 'ABC Dry Powder • Mounted outside Room 101 (Sample).',
          ),
          FloorMapMarker(
            id: 'fe_2',
            label: 'Fire Extinguisher FE-2',
            shortCode: 'FE-2',
            type: MapElementType.extinguisher,
            x: 0.44,
            y: 0.43,
            detail: 'ABC Dry Powder • Central lobby outside Medical Room (Sample).',
          ),
          FloorMapMarker(
            id: 'fe_3',
            label: 'Fire Extinguisher FE-3',
            shortCode: 'FE-3',
            type: MapElementType.extinguisher,
            x: 0.70,
            y: 0.43,
            detail: 'CO₂ Extinguisher • Corridor outside Science Lab (Sample).',
          ),
          FloorMapMarker(
            id: 'stair_a_pin',
            label: 'Staircase A (West)',
            shortCode: 'ST-A',
            type: MapElementType.staircase,
            x: 0.90,
            y: 0.25,
            detail: 'Connects Floor 1 & Ground • Keep landings clear.',
          ),
          FloorMapMarker(
            id: 'stair_b_pin',
            label: 'Staircase B (East)',
            shortCode: 'ST-B',
            type: MapElementType.staircase,
            x: 0.90,
            y: 0.61,
            detail: 'Direct discharge toward North Playground assembly zone.',
          ),
        ],
        evacuationPaths: [
          // Central corridor to Main Exit -> Assembly Area
          [
            MapPoint(0.18, 0.43),
            MapPoint(0.44, 0.43),
            MapPoint(0.44, 0.75),
            MapPoint(0.44, 0.87),
          ],
          // Corridor west exit
          [
            MapPoint(0.18, 0.43),
            MapPoint(0.05, 0.43),
          ],
          // Corridor east branch & stairs
          [
            MapPoint(0.44, 0.43),
            MapPoint(0.84, 0.43),
            MapPoint(0.95, 0.43),
          ],
          [
            MapPoint(0.90, 0.61),
            MapPoint(0.90, 0.87),
            MapPoint(0.76, 0.87),
          ],
        ],
      ),
      SchoolFloorPlan(
        floorNumber: 1,
        label: 'First Floor',
        title: 'Block A — First Floor (Sample)',
        zones: [
          FloorMapZone(
            id: 'rm_201',
            label: 'Room 201',
            subtitle: 'Grade 8A',
            type: MapElementType.classroom,
            x: 0.06,
            y: 0.14,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Walk east along the corridor to Stair A. Never wait in doorways.',
          ),
          FloorMapZone(
            id: 'rm_202',
            label: 'Room 202',
            subtitle: 'Grade 8B',
            type: MapElementType.classroom,
            x: 0.32,
            y: 0.14,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Use Stair A or Stair B depending on whichever path is smoke-free.',
          ),
          FloorMapZone(
            id: 'rm_comp',
            label: 'Computer Lab',
            subtitle: 'IT Wing',
            type: MapElementType.classroom,
            x: 0.58,
            y: 0.14,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Exit quickly to Stair A; leave devices behind. CO₂ extinguisher nearby.',
          ),
          FloorMapZone(
            id: 'rm_203',
            label: 'Room 203',
            subtitle: 'Grade 9A',
            type: MapElementType.classroom,
            x: 0.06,
            y: 0.50,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Head straight along the central corridor to Stair B in single file.',
          ),
          FloorMapZone(
            id: 'rm_204',
            label: 'Room 204',
            subtitle: 'Grade 9B',
            type: MapElementType.classroom,
            x: 0.32,
            y: 0.50,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Follow teacher toward Stair B and proceed to North Playground below.',
          ),
          FloorMapZone(
            id: 'rm_staff',
            label: 'Staff Room',
            subtitle: 'Faculty',
            type: MapElementType.classroom,
            x: 0.58,
            y: 0.50,
            width: 0.24,
            height: 0.22,
            safetyNote:
                'Collect floor attendance sheets and guide nearby corridors toward Stair B.',
          ),
          FloorMapZone(
            id: 'zone_assembly_ref',
            label: 'Down to Assembly Area',
            subtitle: 'Ground Floor • North Playground',
            type: MapElementType.assembly,
            x: 0.06,
            y: 0.79,
            width: 0.76,
            height: 0.16,
            safetyNote:
                'After descending Stair A or B, exit to the Ground Floor North Playground.',
          ),
          FloorMapZone(
            id: 'stair_a_f1',
            label: 'Stair A',
            subtitle: 'Down',
            type: MapElementType.staircase,
            x: 0.85,
            y: 0.14,
            width: 0.10,
            height: 0.22,
            safetyNote:
                'Primary downward route to Ground Floor North corridor & Main Exit.',
          ),
          FloorMapZone(
            id: 'stair_b_f1',
            label: 'Stair B',
            subtitle: 'Down',
            type: MapElementType.staircase,
            x: 0.85,
            y: 0.50,
            width: 0.10,
            height: 0.22,
            safetyNote:
                'Secondary downward route leading directly outside to Assembly Area.',
          ),
        ],
        markers: [
          FloorMapMarker(
            id: 'fe_4',
            label: 'Fire Extinguisher FE-4',
            shortCode: 'FE-4',
            type: MapElementType.extinguisher,
            x: 0.24,
            y: 0.43,
            detail: 'ABC Dry Powder • Outside Room 201 / 203 (Sample).',
          ),
          FloorMapMarker(
            id: 'fe_5',
            label: 'Fire Extinguisher FE-5',
            shortCode: 'FE-5',
            type: MapElementType.extinguisher,
            x: 0.70,
            y: 0.43,
            detail: 'CO₂ Extinguisher • Outside Computer Lab (Sample).',
          ),
          FloorMapMarker(
            id: 'stair_a_f1_pin',
            label: 'Staircase A (Down)',
            shortCode: 'ST-A',
            type: MapElementType.staircase,
            x: 0.90,
            y: 0.25,
            detail: 'Use handrail, stay single file, walk downward calmly.',
          ),
          FloorMapMarker(
            id: 'stair_b_f1_pin',
            label: 'Staircase B (Down)',
            shortCode: 'ST-B',
            type: MapElementType.staircase,
            x: 0.90,
            y: 0.61,
            detail: 'Direct exit route to North Playground on Ground Floor.',
          ),
        ],
        evacuationPaths: [
          [
            MapPoint(0.18, 0.43),
            MapPoint(0.90, 0.43),
            MapPoint(0.90, 0.25),
          ],
          [
            MapPoint(0.44, 0.43),
            MapPoint(0.90, 0.43),
            MapPoint(0.90, 0.61),
            MapPoint(0.90, 0.87),
            MapPoint(0.76, 0.87),
          ],
        ],
      ),
    ];
  }
}
