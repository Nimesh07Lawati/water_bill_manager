import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/consumer/consumer_model.dart';

// ── Screen ────────────────────────────────────────────────────────────────────

class AdminConsumersScreen extends ConsumerStatefulWidget {
  const AdminConsumersScreen({super.key});

  @override
  ConsumerState<AdminConsumersScreen> createState() =>
      _AdminConsumersScreenState();
}

class _AdminConsumersScreenState extends ConsumerState<AdminConsumersScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;

  final List<ConsumerModel> _consumers = List.from(stubConsumers);
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ── Filtering ─────────────────────────────────────────────────────────────

  List<ConsumerModel> get _filtered {
    List<ConsumerModel> list = _consumers;

    // Tab filter
    if (_tabController.index == 1) {
      list = list.where((c) => c.isActive).toList();
    }
    if (_tabController.index == 2) {
      list = list.where((c) => !c.isActive).toList();
    }

    // Search
    if (_query.isNotEmpty) {
      list = list
          .where(
            (c) =>
                c.name.toLowerCase().contains(_query) ||
                c.id.toLowerCase().contains(_query) ||
                c.meterNumber.toLowerCase().contains(_query) ||
                c.address.toLowerCase().contains(_query),
          )
          .toList();
    }
    return list;
  }

  int get _activeCount => _consumers.where((c) => c.isActive).length;
  int get _inactiveCount => _consumers.where((c) => !c.isActive).length;

  // ── Actions ───────────────────────────────────────────────────────────────

  void _openDetail(ConsumerModel consumer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ConsumerDetailSheet(
        consumer: consumer,
        onEdit: (updated) {
          setState(() {
            final idx = _consumers.indexWhere((c) => c.id == updated.id);
            if (idx != -1) _consumers[idx] = updated;
          });
        },
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.consumers),
        centerTitle: false,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          // Selected tab label — white so it stands out on the primary-colored AppBar
          labelColor: Colors.white,
          // Unselected tabs slightly dimmed
          unselectedLabelColor: Colors.white.withValues(alpha: 0.55),
          // Indicator line under the active tab
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: [
            Tab(text: '${s.all} (${_consumers.length})'),
            Tab(text: '${s.active} ($_activeCount)'),
            Tab(text: '${s.inactive} ($_inactiveCount)'),
          ],
        ),
      ),

      body: Column(
        children: [
          /// ── Search Bar ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: s.searchConsumers,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          /// ── Count label ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Text(
                  s.showingCount(filtered.length),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          /// ── List ────────────────────────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_search_rounded,
                          size: 56,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.noConsumersFound,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _ConsumerCard(
                      consumer: filtered[i],
                      onTap: () => _openDetail(filtered[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Consumer Card ─────────────────────────────────────────────────────────────

class _ConsumerCard extends StatelessWidget {
  const _ConsumerCard({required this.consumer, required this.onTap});

  final ConsumerModel consumer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDue = consumer.outstandingDue > 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasDue
                ? AppColors.warning.withValues(alpha: 0.3)
                : theme.colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ── Top row: avatar + name + status ──────────────────────────
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      consumer.name[0].toUpperCase(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        consumer.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        consumer.id,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: consumer.isActive
                        ? AppColors.success.withValues(alpha: 0.1)
                        : theme.colorScheme.outline.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    consumer.isActive ? 'Active' : 'Inactive',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: consumer.isActive
                          ? AppColors.success
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Divider(
              height: 1,
              color: theme.colorScheme.outline.withValues(alpha: 0.1),
            ),
            const SizedBox(height: 10),

            /// ── Info grid ────────────────────────────────────────────────
            Row(
              children: [
                _InfoChip(
                  icon: Icons.location_on_rounded,
                  label: consumer.address,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _InfoChip(
                    icon: Icons.speed_rounded,
                    label: consumer.meterNumber,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: _InfoChip(
                    icon: Icons.water_drop_rounded,
                    label: consumer.lastReading,
                    color: Colors.teal,
                  ),
                ),
                Expanded(
                  child: _InfoChip(
                    icon: Icons.account_balance_wallet_rounded,
                    label: consumer.outstandingDue == 0
                        ? 'Paid'
                        : 'Rs. ${consumer.outstandingDue.toStringAsFixed(0)}',
                    color: hasDue ? AppColors.warning : AppColors.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ── Consumer Detail Bottom Sheet ──────────────────────────────────────────────

class _ConsumerDetailSheet extends StatefulWidget {
  const _ConsumerDetailSheet({required this.consumer, required this.onEdit});

  final ConsumerModel consumer;
  final void Function(ConsumerModel) onEdit;

  @override
  State<_ConsumerDetailSheet> createState() => _ConsumerDetailSheetState();
}

class _ConsumerDetailSheetState extends State<_ConsumerDetailSheet> {
  bool _editing = false;

  late final _nameCtrl = TextEditingController(text: widget.consumer.name);
  late final _addressCtrl = TextEditingController(
    text: widget.consumer.address,
  );
  late final _meterCtrl = TextEditingController(
    text: widget.consumer.meterNumber,
  );
  late bool _isActive = widget.consumer.isActive;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _meterCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final updated = widget.consumer.copyWith(
      name: _nameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      meterNumber: _meterCtrl.text.trim(),
      isActive: _isActive,
    );
    widget.onEdit(updated);
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.consumer;
    final hasDue = c.outstandingDue > 0;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          /// ── Header ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      c.name[0].toUpperCase(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        c.id,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    if (_editing) {
                      _save();
                    } else {
                      setState(() => _editing = true);
                    }
                  },
                  icon: Icon(
                    _editing ? Icons.check_rounded : Icons.edit_rounded,
                    size: 18,
                  ),
                  label: Text(_editing ? 'Save' : 'Edit'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          Divider(color: theme.colorScheme.outline.withValues(alpha: 0.1)),

          /// ── Body ──────────────────────────────────────────────────────
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_editing) ...[
                    /// Edit fields
                    _SheetField(label: 'Full Name', controller: _nameCtrl),
                    const SizedBox(height: 12),
                    _SheetField(label: 'Address', controller: _addressCtrl),
                    const SizedBox(height: 12),
                    _SheetField(label: 'Meter Number', controller: _meterCtrl),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('Status', style: theme.textTheme.bodyMedium),
                        const Spacer(),
                        Switch.adaptive(
                          value: _isActive,
                          onChanged: (v) => setState(() => _isActive = v),
                          activeThumbColor: AppColors.success,
                        ),
                        Text(
                          _isActive ? 'Active' : 'Inactive',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _isActive
                                ? AppColors.success
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ] else ...[
                    /// View fields
                    _DetailRow(
                      icon: Icons.location_on_rounded,
                      label: 'Address',
                      value: c.address,
                      color: theme.colorScheme.primary,
                    ),
                    _DetailRow(
                      icon: Icons.speed_rounded,
                      label: 'Meter Number',
                      value: c.meterNumber,
                      color: theme.colorScheme.primary,
                    ),
                    _DetailRow(
                      icon: Icons.water_drop_rounded,
                      label: 'Last Reading',
                      value: c.lastReading,
                      color: Colors.teal,
                    ),
                    _DetailRow(
                      icon: Icons.account_balance_wallet_rounded,
                      label: 'Outstanding Due',
                      value: c.outstandingDue == 0
                          ? 'Fully Paid'
                          : 'Rs. ${c.outstandingDue.toStringAsFixed(0)}',
                      color: hasDue ? AppColors.warning : AppColors.success,
                    ),
                    _DetailRow(
                      icon: Icons.circle_rounded,
                      label: 'Status',
                      value: c.isActive ? 'Active' : 'Inactive',
                      color: c.isActive
                          ? AppColors.success
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}
