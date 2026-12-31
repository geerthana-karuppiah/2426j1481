import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/emergency_contact.dart';
import '../services/contact_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_spacing.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/responsive_layout.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/status_badge.dart';
import '../widgets/safety/contact_tile.dart';

/// Emergency Contacts directory covering Police, Fire Services, Ambulance,
/// School Administration, and Teachers using clearly labeled sample data.
class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({
    super.key,
    this.service = const ContactService(),
  });

  final ContactService service;

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  late final List<EmergencyContact> _allContacts;
  final TextEditingController _searchController = TextEditingController();
  ContactCategory? _selectedCategory;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _allContacts = widget.service.getSampleContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EmergencyContact> get _filteredContacts {
    final normalized = _query.trim().toLowerCase();
    return _allContacts.where((contact) {
      final matchesCategory =
          _selectedCategory == null || contact.category == _selectedCategory;
      final matchesQuery = normalized.isEmpty ||
          contact.name.toLowerCase().contains(normalized) ||
          contact.role.toLowerCase().contains(normalized) ||
          contact.phone.toLowerCase().contains(normalized) ||
          contact.category.label.toLowerCase().contains(normalized);
      return matchesCategory && matchesQuery;
    }).toList(growable: false);
  }

  void _clearFilters() {
    setState(() {
      _selectedCategory = null;
      _query = '';
      _searchController.clear();
    });
  }

  Future<void> _copyNumber(EmergencyContact contact) async {
    await Clipboard.setData(ClipboardData(text: contact.phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${contact.name}: ${contact.phone} (Sample)'),
      ),
    );
  }

  Future<void> _showCallPreview(EmergencyContact contact) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(contact.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(contact.role),
            const SizedBox(height: AppSpacing.md),
            Text(
              contact.phone,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            const StatusBadge(
              label: 'Sample Data Only',
              tone: StatusBadgeTone.warning,
              icon: AppIcons.warning,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'This is a placeholder demo number. Replace it with your verified local emergency or school contact before real use.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _copyNumber(contact);
            },
            child: const Text('Copy Number'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.safetyOrange,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final safety = context.safetyColors;
    final filtered = _filteredContacts;
    final hasFilters = _selectedCategory != null || _query.trim().isNotEmpty;

    final urgentContacts = _allContacts
        .where(
          (c) =>
              c.isPrimary &&
              (c.category == ContactCategory.police ||
                  c.category == ContactCategory.fire ||
                  c.category == ContactCategory.ambulance),
        )
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts')),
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
                            'Emergency Directory',
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Administration, teachers, fire, ambulance & police',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const StatusBadge(
                      label: 'Sample Data',
                      tone: StatusBadgeTone.warning,
                      icon: AppIcons.warning,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Clear sample data notice
                AppCard(
                  color: safety.warningContainer.withValues(alpha: 0.5),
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
                          'All names and 555-01xx phone numbers below are clearly labeled sample data for preview and testing — replace with verified local contacts before deployment.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Urgent quick-access banner cards
                if (!hasFilters) ...[
                  const SectionHeader(
                    title: 'Urgent Emergency Services',
                    subtitle: '24/7 dispatch lines (sample placeholders)',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 3,
                    desktopColumns: 3,
                    tabletBreakpoint: 680,
                    children: urgentContacts
                        .map(
                          (contact) => _UrgentQuickCard(
                            contact: contact,
                            onTap: () => _showCallPreview(contact),
                          ),
                        )
                        .toList(growable: false),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],

                // Search input
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search police, fire, nurse, principal, teacher...',
                    prefixIcon: const Icon(AppIcons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(AppIcons.close),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Category chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      for (final category in ContactCategory.values) ...[
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (_) => setState(
                            () => _selectedCategory =
                                _selectedCategory == category ? null : category,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                SectionHeader(
                  title: _selectedCategory == null
                      ? 'All Contacts (Sample)'
                      : '${_selectedCategory!.label} Contacts',
                  subtitle: '${filtered.length} entr'
                      '${filtered.length == 1 ? 'y' : 'ies'} available offline',
                  actionLabel: hasFilters ? 'Reset' : null,
                  onAction: hasFilters ? _clearFilters : null,
                ),
                const SizedBox(height: AppSpacing.md),

                if (filtered.isEmpty)
                  EmptyState(
                    icon: AppIcons.search,
                    title: 'No matching contacts',
                    message:
                        'Try a different name, role, or clear the selected category.',
                    actionLabel: 'Show All Contacts',
                    onAction: _clearFilters,
                  )
                else
                  ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 2,
                    desktopColumns: 2,
                    tabletBreakpoint: 720,
                    children: filtered
                        .map(
                          (contact) => ContactTile(
                            contact: contact,
                            onCopy: () => _copyNumber(contact),
                            onCallPreview: () => _showCallPreview(contact),
                          ),
                        )
                        .toList(growable: false),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UrgentQuickCard extends StatelessWidget {
  const _UrgentQuickCard({
    required this.contact,
    required this.onTap,
  });

  final EmergencyContact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final (List<Color> gradient, IconData icon) = switch (contact.category) {
      ContactCategory.police => (
          const [Color(0xFF0B1F3A), Color(0xFF1D4ED8)],
          AppIcons.security,
        ),
      ContactCategory.fire => (
          const [Color(0xFF4A2508), AppColors.safetyOrange],
          AppIcons.fire,
        ),
      _ => (
          const [Color(0xFF5C1111), AppColors.emergencyLight],
          AppIcons.medical,
        ),
    };

    return Material(
      borderRadius: AppRadius.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.16),
                      borderRadius: AppRadius.input,
                    ),
                    child: Icon(
                      icon,
                      color: AppColors.white,
                      size: AppIconSize.md,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    AppIcons.phone,
                    color: AppColors.white,
                    size: AppIconSize.sm,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                contact.category.label.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.8),
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                contact.phone,
                style: textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Sample number • Tap for details',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
