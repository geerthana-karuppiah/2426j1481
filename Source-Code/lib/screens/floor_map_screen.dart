import 'package:material_ui/material_ui.dart';

import '../models/floor_map.dart';
import '../services/floor_map_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/safety/school_floor_map_view.dart';

/// Interactive sample school floor map showing classrooms, exits, staircases,
/// fire extinguishers, dashed evacuation pathways, and the assembly area.
class FloorMapScreen extends StatefulWidget {
  const FloorMapScreen({
    super.key,
    this.service = const FloorMapService(),
  });

  final FloorMapService service;

  @override
  State<FloorMapScreen> createState() => _FloorMapScreenState();
}

class _FloorMapScreenState extends State<FloorMapScreen> {
  late final List<SchoolFloorPlan> _plans;
  final TransformationController _transformController =
      TransformationController();

  int _selectedFloorIndex = 0;
  bool _showRoutes = true;
  bool _showExits = true;
  bool _showStaircases = true;
  bool _showExtinguishers = true;
  bool _showAssembly = true;

  FloorMapZone? _selectedZone;
  FloorMapMarker? _selectedMarker;

  @override
  void initState() {
    super.initState();
    _plans = widget.service.getSampleFloorPlans();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  SchoolFloorPlan get _activePlan => _plans[_selectedFloorIndex];

  void _selectFloor(int index) {
    setState(() {
      _selectedFloorIndex = index;
      _selectedZone = null;
      _selectedMarker = null;
      _transformController.value = Matrix4.identity();
    });
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;
    final plan = _activePlan;
    final selectedId = _selectedZone?.id ?? _selectedMarker?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Sample Floor Map')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppBreakpoints.maxContentWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'School Floor Map',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Classrooms, exits, staircases, extinguishers & assembly area',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const StatusBadge(
                      label: 'Sample Map',
                      tone: StatusBadgeTone.warning,
                      icon: AppIcons.warning,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Prominent sample disclaimer
                AppCard(
                  color: safety.warningContainer.withValues(alpha: 0.45),
                  borderColor: safety.warning.withValues(alpha: 0.35),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        AppIcons.info,
                        color: safety.warning,
                        size: AppIconSize.md,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Sample schematic only — not an official architectural blueprint. Replace room numbers, exits, and extinguisher locations with verified campus plans before real-world use.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Floor switcher + reset zoom
                Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (var i = 0; i < _plans.length; i++) ...[
                              if (i > 0) const SizedBox(width: AppSpacing.sm),
                              ChoiceChip(
                                avatar: const Icon(
                                  Icons.layers_outlined,
                                  size: AppIconSize.xs,
                                ),
                                label: Text(_plans[i].label),
                                selected: i == _selectedFloorIndex,
                                onSelected: (_) => _selectFloor(i),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _resetZoom,
                      icon: const Icon(AppIcons.refresh, size: AppIconSize.xs),
                      label: const Text('Reset View'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Layer visibility toggles
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('Routes'),
                        selected: _showRoutes,
                        onSelected: (v) => setState(() => _showRoutes = v),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        label: const Text('Exits'),
                        selected: _showExits,
                        onSelected: (v) => setState(() => _showExits = v),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        label: const Text('Staircases'),
                        selected: _showStaircases,
                        onSelected: (v) => setState(() => _showStaircases = v),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        label: const Text('Extinguishers'),
                        selected: _showExtinguishers,
                        onSelected: (v) =>
                            setState(() => _showExtinguishers = v),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        label: const Text('Assembly'),
                        selected: _showAssembly,
                        onSelected: (v) => setState(() => _showAssembly = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Interactive map canvas
                SectionHeader(
                  title: plan.title,
                  subtitle: 'Pinch or scroll to zoom • Tap any room or marker',
                ),
                const SizedBox(height: AppSpacing.sm),
                SchoolFloorMapView(
                  floorPlan: plan,
                  showRoutes: _showRoutes,
                  showExits: _showExits,
                  showStaircases: _showStaircases,
                  showExtinguishers: _showExtinguishers,
                  showAssembly: _showAssembly,
                  selectedId: selectedId,
                  transformationController: _transformController,
                  onZoneTap: (zone) => setState(() {
                    _selectedZone = zone;
                    _selectedMarker = null;
                  }),
                  onMarkerTap: (marker) => setState(() {
                    _selectedMarker = marker;
                    _selectedZone = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Inspector card for tapped room or marker
                if (_selectedZone != null || _selectedMarker != null) ...[
                  AppCard(
                    borderColor: AppColors.safetyOrange.withValues(alpha: 0.6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: AppRadius.input,
                          ),
                          child: Icon(
                            _elementIcon(
                              _selectedZone?.type ?? _selectedMarker!.type,
                            ),
                            color: AppColors.safetyOrange,
                            size: AppIconSize.md,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _selectedZone?.label ??
                                          _selectedMarker!.label,
                                      style: textTheme.titleSmall,
                                    ),
                                  ),
                                  StatusBadge(
                                    label: (_selectedZone?.type ??
                                            _selectedMarker!.type)
                                        .label,
                                    tone: StatusBadgeTone.accent,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                _selectedZone?.subtitle ??
                                    _selectedMarker!.shortCode,
                                style: textTheme.labelSmall,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                _selectedZone?.safetyNote ??
                                    _selectedMarker!.detail,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],

                // Summary counts
                ResponsiveGrid(
                  mobileColumns: 2,
                  tabletColumns: 4,
                  desktopColumns: 4,
                  desktopBreakpoint: 820,
                  children: [
                    _MapCountTile(
                      label: 'Classrooms',
                      value: '${plan.countZones(MapElementType.classroom)}',
                      icon: Icons.meeting_room_outlined,
                      color: colorScheme.primary,
                      bg: colorScheme.primaryContainer,
                    ),
                    _MapCountTile(
                      label: 'Exits',
                      value: '${plan.countMarkers(MapElementType.exit)}',
                      icon: Icons.exit_to_app_rounded,
                      color: safety.safe,
                      bg: safety.safeContainer,
                    ),
                    _MapCountTile(
                      label: 'Staircases',
                      value: '${plan.countZones(MapElementType.staircase)}',
                      icon: Icons.stairs_rounded,
                      color: safety.info,
                      bg: safety.infoContainer,
                    ),
                    _MapCountTile(
                      label: 'Extinguishers',
                      value:
                          '${plan.countMarkers(MapElementType.extinguisher)}',
                      icon: AppIcons.fire,
                      color: safety.emergency,
                      bg: safety.emergencyContainer,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Legend card
                const SectionHeader(
                  title: 'Map Legend',
                  subtitle: 'Symbols used in this sample diagram',
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Wrap(
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.md,
                    children: const [
                      _LegendItem(
                        color: AppColors.navy,
                        icon: Icons.meeting_room_outlined,
                        label: 'Classroom / Lab',
                      ),
                      _LegendItem(
                        color: Color(0xFF15803D),
                        icon: Icons.exit_to_app_rounded,
                        label: 'Emergency Exit',
                      ),
                      _LegendItem(
                        color: Color(0xFF1D4ED8),
                        icon: Icons.stairs_rounded,
                        label: 'Staircase',
                      ),
                      _LegendItem(
                        color: AppColors.emergencyLight,
                        icon: AppIcons.fire,
                        label: 'Fire Extinguisher',
                      ),
                      _LegendItem(
                        color: AppColors.safeLight,
                        icon: AppIcons.evacuation,
                        label: 'Assembly Area',
                      ),
                      _LegendItem(
                        color: AppColors.safetyOrange,
                        icon: Icons.route_rounded,
                        label: 'Evacuation Route',
                      ),
                    ],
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

IconData _elementIcon(MapElementType type) => switch (type) {
      MapElementType.classroom => Icons.meeting_room_outlined,
      MapElementType.exit => Icons.exit_to_app_rounded,
      MapElementType.staircase => Icons.stairs_rounded,
      MapElementType.extinguisher => AppIcons.fire,
      MapElementType.assembly => AppIcons.evacuation,
      MapElementType.medical => AppIcons.medical,
    };

class _MapCountTile extends StatelessWidget {
  const _MapCountTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bg,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadius.input,
            ),
            child: Icon(icon, color: color, size: AppIconSize.sm),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.icon,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 14, color: AppColors.white),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
