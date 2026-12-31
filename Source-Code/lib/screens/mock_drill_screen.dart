import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/mock_drill.dart';
import '../services/drill_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';

enum _DrillPhase { briefing, active, summary }

/// Interactive Mock Evacuation Drill module with drill instructions, live timer,
/// participation checklist, and saved completion summary.
class MockDrillScreen extends StatefulWidget {
  const MockDrillScreen({
    super.key,
    this.service = const DrillService(),
  });

  final DrillService service;

  @override
  State<MockDrillScreen> createState() => _MockDrillScreenState();
}

class _MockDrillScreenState extends State<MockDrillScreen> {
  late final List<MockDrillScenario> _scenarios;
  final TextEditingController _notesController = TextEditingController();

  late MockDrillScenario _selectedScenario;
  _DrillPhase _phase = _DrillPhase.briefing;

  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isPaused = false;
  int _participantCount = 28;
  final Set<String> _checkedTaskIds = {};

  DrillCompletionSummary? _latestSummary;
  List<DrillCompletionSummary> _history = const [];

  @override
  void initState() {
    super.initState();
    _scenarios = widget.service.getScenarios();
    _selectedScenario = _scenarios.first;
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final loaded = await widget.service.loadHistory();
    if (!mounted) return;
    setState(() => _history = loaded);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  void _startDrill() {
    _timer?.cancel();
    setState(() {
      _phase = _DrillPhase.active;
      _elapsedSeconds = 0;
      _isPaused = false;
      _checkedTaskIds.clear();
      _notesController.clear();
    });
    _runTimer();
  }

  void _runTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _isPaused) return;
      setState(() => _elapsedSeconds += 1);
    });
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
  }

  void _toggleTask(String id) {
    setState(() {
      if (_checkedTaskIds.contains(id)) {
        _checkedTaskIds.remove(id);
      } else {
        _checkedTaskIds.add(id);
      }
    });
  }

  Future<void> _finishDrill() async {
    _timer?.cancel();
    final tasks = _selectedScenario.participationChecklist;
    final missed = tasks
        .where((task) => !_checkedTaskIds.contains(task.id))
        .map((task) => task.title)
        .toList(growable: false);

    final now = DateTime.now();
    final summary = DrillCompletionSummary(
      id: 'drill_${now.millisecondsSinceEpoch}',
      scenarioId: _selectedScenario.id,
      scenarioTitle: _selectedScenario.title,
      completedAtIso: now.toIso8601String(),
      elapsedSeconds: _elapsedSeconds,
      targetSeconds: _selectedScenario.targetSeconds,
      participantCount: _participantCount,
      completedTasks: _checkedTaskIds.length,
      totalTasks: tasks.length,
      missedTaskTitles: missed,
      notes: _notesController.text.trim(),
    );

    final updatedHistory = await widget.service.saveSummary(summary);
    if (!mounted) return;
    setState(() {
      _latestSummary = summary;
      _history = updatedHistory;
      _phase = _DrillPhase.summary;
    });
  }

  void _resetToBriefing() {
    _timer?.cancel();
    setState(() {
      _phase = _DrillPhase.briefing;
      _elapsedSeconds = 0;
      _isPaused = false;
      _checkedTaskIds.clear();
    });
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _formatShortDate(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mock Evacuation Drill')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: AppBreakpoints.maxFocusedWidth,
            child: switch (_phase) {
              _DrillPhase.briefing => _buildBriefing(context),
              _DrillPhase.active => _buildActiveDrill(context),
              _DrillPhase.summary => _buildSummary(context),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBriefing(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;
    final scenario = _selectedScenario;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mock Drill Practice', style: textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Run timed evacuation rehearsals with checklists & summaries',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const StatusBadge(
              label: 'Practice Only',
              tone: StatusBadgeTone.warning,
              icon: AppIcons.warning,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Scenario chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < _scenarios.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  avatar: Icon(
                    _drillIcon(_scenarios[i].type),
                    size: AppIconSize.xs,
                  ),
                  label: Text(_scenarios[i].shortLabel),
                  selected: _scenarios[i].id == scenario.id,
                  onSelected: (_) =>
                      setState(() => _selectedScenario = _scenarios[i]),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Briefing hero card
        Container(
          padding: AppSpacing.cardPaddingLarge,
          decoration: const BoxDecoration(
            borderRadius: AppRadius.cardLarge,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.navyDark,
                AppColors.navy,
                AppColors.navyLight,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: AppSpacing.badgePadding,
                    decoration: BoxDecoration(
                      color: AppColors.safetyOrange.withValues(alpha: 0.22),
                      borderRadius: AppRadius.badge,
                    ),
                    child: Text(
                      'TARGET: ${_formatDuration(scenario.targetSeconds)}',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.safetyOrangeLight,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _drillIcon(scenario.type),
                    color: AppColors.white,
                    size: AppIconSize.lg,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                scenario.title,
                style: textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                scenario.briefing,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.84),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  const Icon(
                    AppIcons.location,
                    size: AppIconSize.xs,
                    color: AppColors.safetyOrangeLight,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Assembly: ${scenario.assemblyZone}',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Participant count selector
        AppCard(
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: AppRadius.input,
                ),
                child: Icon(
                  Icons.groups_rounded,
                  color: colorScheme.primary,
                  size: AppIconSize.md,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Participants Expected', style: textTheme.titleSmall),
                    Text(
                      'Students & staff in this practice group',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Decrease participants',
                onPressed: _participantCount > 1
                    ? () => setState(() => _participantCount -= 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Text(
                '$_participantCount',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              IconButton(
                tooltip: 'Increase participants',
                onPressed: () => setState(() => _participantCount += 1),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Drill instructions
        const SectionHeader(
          title: 'Drill Instructions',
          subtitle: 'Review these steps with participants before starting',
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            children: [
              for (var i = 0; i < scenario.instructions.length; i++) ...[
                if (i > 0) ...[
                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: AppRadius.input,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        scenario.instructions[i],
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        FilledButton.icon(
          onPressed: _startDrill,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.safetyOrange,
            foregroundColor: AppColors.white,
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start Mock Drill'),
        ),

        if (_history.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxl),
          const SectionHeader(
            title: 'Recent Drill Summaries',
            subtitle: 'Saved locally on this device',
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < _history.take(3).length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _history[i].metTargetTime
                          ? safety.safeContainer
                          : safety.warningContainer,
                      borderRadius: AppRadius.input,
                    ),
                    child: Icon(
                      _history[i].metTargetTime
                          ? AppIcons.checkCircle
                          : AppIcons.clock,
                      color: _history[i].metTargetTime
                          ? safety.safe
                          : safety.warning,
                      size: AppIconSize.sm,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _history[i].scenarioTitle,
                          style: textTheme.titleSmall,
                        ),
                        Text(
                          '${_formatShortDate(_history[i].completedAtIso)} • ${_history[i].participantCount} participants',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatDuration(_history[i].elapsedSeconds),
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${_history[i].completionPercent}% done',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildActiveDrill(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;
    final scenario = _selectedScenario;
    final tasks = scenario.participationChecklist;
    final doneCount = _checkedTaskIds.length;
    final progress = tasks.isEmpty ? 0.0 : doneCount / tasks.length;
    final isOverTarget = _elapsedSeconds > scenario.targetSeconds;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Active timer banner
        Container(
          padding: AppSpacing.cardPaddingLarge,
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardLarge,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isOverTarget
                  ? const [Color(0xFF4A2508), AppColors.safetyOrangeDark]
                  : const [AppColors.navyDark, AppColors.navy, AppColors.navyLight],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusBadge(
                    label: _isPaused ? 'PAUSED' : 'MOCK DRILL ACTIVE',
                    tone: _isPaused
                        ? StatusBadgeTone.warning
                        : StatusBadgeTone.accent,
                  ),
                  const Spacer(),
                  Text(
                    'Target ${_formatDuration(scenario.targetSeconds)}',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatDuration(_elapsedSeconds),
                    style: textTheme.displaySmall?.copyWith(
                      fontSize: 44,
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: _togglePause,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.white,
                      side: BorderSide(
                        color: AppColors.white.withValues(alpha: 0.35),
                      ),
                    ),
                    icon: Icon(
                      _isPaused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                    ),
                    label: Text(_isPaused ? 'Resume' : 'Pause'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: AppRadius.badge,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: AppColors.white.withValues(alpha: 0.18),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    doneCount == tasks.length
                        ? AppColors.safeDark
                        : AppColors.safetyOrange,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '$doneCount of ${tasks.length} participation steps checked • $_participantCount participants',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.84),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Participation checklist
        const SectionHeader(
          title: 'Participation Checklist',
          subtitle: 'Check off each milestone as the group completes it',
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < tasks.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          AppCard(
            onTap: () => _toggleTask(tasks[i].id),
            borderColor: _checkedTaskIds.contains(tasks[i].id)
                ? safety.safe.withValues(alpha: 0.45)
                : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _checkedTaskIds.contains(tasks[i].id),
                  activeColor: safety.safe,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  onChanged: (_) => _toggleTask(tasks[i].id),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tasks[i].title,
                              style: textTheme.titleSmall?.copyWith(
                                decoration:
                                    _checkedTaskIds.contains(tasks[i].id)
                                        ? TextDecoration.lineThrough
                                        : null,
                                color: _checkedTaskIds.contains(tasks[i].id)
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.onSurface,
                              ),
                            ),
                          ),
                          if (tasks[i].isRequired)
                            StatusBadge(
                              label: 'Required',
                              tone: _checkedTaskIds.contains(tasks[i].id)
                                  ? StatusBadgeTone.safe
                                  : StatusBadgeTone.accent,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(tasks[i].detail, style: textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),

        // Optional notes
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Facilitator Notes (Optional)',
            hintText: 'Record bottlenecks, blocked doors, or follow-up actions...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _resetToBriefing,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: _finishDrill,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.safetyOrange,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(50),
                ),
                icon: const Icon(AppIcons.checkCircle),
                label: const Text('Complete & Summary'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final summary = _latestSummary;
    if (summary == null) return _buildBriefing(context);

    final textTheme = Theme.of(context).textTheme;
    final safety = context.safetyColors;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Result hero card
        Container(
          padding: AppSpacing.cardPaddingLarge,
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardLarge,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: summary.metTargetTime
                  ? const [Color(0xFF0E3D2A), Color(0xFF15803D)]
                  : const [Color(0xFF4A2508), AppColors.safetyOrangeDark],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const StatusBadge(
                    label: 'SUMMARY SAVED',
                    tone: StatusBadgeTone.safe,
                    icon: AppIcons.checkCircle,
                  ),
                  const Spacer(),
                  Icon(
                    summary.metTargetTime
                        ? AppIcons.checkCircle
                        : AppIcons.clock,
                    color: AppColors.white,
                    size: AppIconSize.lg,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                summary.metTargetTime
                    ? 'Target Time Met!'
                    : 'Drill Completed Over Target',
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${summary.scenarioTitle} • ${_formatShortDate(summary.completedAtIso)}',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        ResponsiveGrid(
          mobileColumns: 2,
          tabletColumns: 4,
          desktopColumns: 4,
          desktopBreakpoint: 760,
          children: [
            _SummaryMetric(
              label: 'Duration',
              value: _formatDuration(summary.elapsedSeconds),
              caption: 'Target ${_formatDuration(summary.targetSeconds)}',
            ),
            _SummaryMetric(
              label: 'Checklist',
              value: '${summary.completionPercent}%',
              caption: '${summary.completedTasks}/${summary.totalTasks} tasks',
            ),
            _SummaryMetric(
              label: 'Participants',
              value: '${summary.participantCount}',
              caption: 'Accounted',
            ),
            _SummaryMetric(
              label: 'Status',
              value: summary.metTargetTime ? 'Pass' : 'Review',
              caption: summary.metTargetTime ? 'On pace' : 'Retry soon',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        if (summary.missedTaskTitles.isNotEmpty) ...[
          const SectionHeader(
            title: 'Items to Follow Up',
            subtitle: 'Unchecked items from this drill session',
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            color: safety.warningContainer.withValues(alpha: 0.45),
            borderColor: safety.warning.withValues(alpha: 0.35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < summary.missedTaskTitles.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        AppIcons.warning,
                        size: AppIconSize.xs,
                        color: safety.warning,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          summary.missedTaskTitles[i],
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ] else ...[
          AppCard(
            color: safety.safeContainer.withValues(alpha: 0.55),
            borderColor: safety.safe.withValues(alpha: 0.4),
            child: Row(
              children: [
                Icon(AppIcons.checkCircle, color: safety.safe),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'All participation checklist items were completed.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],

        if (summary.notes.isNotEmpty) ...[
          const SectionHeader(title: 'Facilitator Notes'),
          const SizedBox(height: AppSpacing.sm),
          AppCard(child: Text(summary.notes, style: textTheme.bodyMedium)),
          const SizedBox(height: AppSpacing.xl),
        ],

        FilledButton.icon(
          onPressed: _resetToBriefing,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.safetyOrange,
            foregroundColor: AppColors.white,
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(AppIcons.refresh),
          label: const Text('Run Another Mock Drill'),
        ),
      ],
    );
  }
}

IconData _drillIcon(DrillType type) => switch (type) {
      DrillType.fire => AppIcons.fire,
      DrillType.earthquake => AppIcons.warning,
      DrillType.weather => Icons.thunderstorm_outlined,
    };

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(caption, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
