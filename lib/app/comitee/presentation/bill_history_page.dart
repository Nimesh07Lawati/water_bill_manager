import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

enum BillStatus { paid, unpaid, overdue }

class BillRecord {
  const BillRecord({
    required this.consumerName,
    required this.meterId,
    required this.month,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.unitsConsumed,
  });

  final String consumerName;
  final String meterId;
  final String month; // e.g. "June 2025"
  final double amount;
  final DateTime dueDate;
  final BillStatus status;
  final double unitsConsumed;
}

// ── Page ──────────────────────────────────────────────────────────────────────

class BillHistoryPage extends ConsumerStatefulWidget {
  const BillHistoryPage({super.key});

  @override
  ConsumerState<BillHistoryPage> createState() => _BillHistoryPageState();
}

class _BillHistoryPageState extends ConsumerState<BillHistoryPage> {
  // Dummy months list — replace with data from your repository
  static const List<String> _months = [
    'All Months',
    'June 2025',
    'May 2025',
    'April 2025',
    'March 2025',
    'February 2025',
    'January 2025',
  ];

  String _selectedMonth = 'All Months';

  // Dummy data — replace with Riverpod provider
  static final List<BillRecord> _allBills = [
    BillRecord(
      consumerName: 'Sita Sharma',
      meterId: 'WB-00422',
      month: 'June 2025',
      amount: 450,
      dueDate: DateTime(2025, 7, 15),
      status: BillStatus.paid,
      unitsConsumed: 18,
    ),
    BillRecord(
      consumerName: 'Hari Prasad',
      meterId: 'WB-00651',
      month: 'June 2025',
      amount: 620,
      dueDate: DateTime(2025, 7, 15),
      status: BillStatus.unpaid,
      unitsConsumed: 25,
    ),
    BillRecord(
      consumerName: 'Ram Bahadur',
      meterId: 'WB-00318',
      month: 'June 2025',
      amount: 380,
      dueDate: DateTime(2025, 7, 15),
      status: BillStatus.overdue,
      unitsConsumed: 15,
    ),
    BillRecord(
      consumerName: 'Gita Rai',
      meterId: 'WB-00209',
      month: 'May 2025',
      amount: 510,
      dueDate: DateTime(2025, 6, 15),
      status: BillStatus.paid,
      unitsConsumed: 20,
    ),
    BillRecord(
      consumerName: 'Bishnu Karki',
      meterId: 'WB-00774',
      month: 'May 2025',
      amount: 290,
      dueDate: DateTime(2025, 6, 15),
      status: BillStatus.paid,
      unitsConsumed: 11,
    ),
    BillRecord(
      consumerName: 'Kamala Thapa',
      meterId: 'WB-00103',
      month: 'April 2025',
      amount: 700,
      dueDate: DateTime(2025, 5, 15),
      status: BillStatus.overdue,
      unitsConsumed: 28,
    ),
  ];

  List<BillRecord> get _filtered => _selectedMonth == 'All Months'
      ? _allBills
      : _allBills.where((b) => b.month == _selectedMonth).toList();

  // Summary counts for the filtered list
  int get _paidCount =>
      _filtered.where((b) => b.status == BillStatus.paid).length;
  int get _unpaidCount =>
      _filtered.where((b) => b.status == BillStatus.unpaid).length;
  int get _overdueCount =>
      _filtered.where((b) => b.status == BillStatus.overdue).length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            /// ── Header ──────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Back + Title row
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          s.billHistory,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    /// Status summary strip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _HeaderStat(
                            label: 'Paid',
                            value: '$_paidCount',
                            color: Colors.greenAccent,
                          ),
                          _Divider(),
                          _HeaderStat(
                            label: 'Unpaid',
                            value: '$_unpaidCount',
                            color: Colors.orangeAccent,
                          ),
                          _Divider(),
                          _HeaderStat(
                            label: 'overdue',
                            value: '$_overdueCount',
                            color: Colors.redAccent.shade100,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// ── Month Filter ────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Row(
                  children: [
                    Text(
                      '${_filtered.length} ${s.bills}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    _MonthDropdown(
                      months: _months,
                      selected: _selectedMonth,
                      onChanged: (v) => setState(() => _selectedMonth = v),
                    ),
                  ],
                ),
              ),
            ),

            /// ── Bill List ───────────────────────────────────────────────
            _filtered.isEmpty
                ? SliverFillRemaining(child: _EmptyState())
                : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    sliver: SliverList.separated(
                      itemCount: _filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          _BillCard(bill: _filtered[index]),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

// ── Month Dropdown ────────────────────────────────────────────────────────────

class _MonthDropdown extends StatelessWidget {
  const _MonthDropdown({
    required this.months,
    required this.selected,
    required this.onChanged,
  });

  final List<String> months;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selected,
          isDense: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
          items: months
              .map((m) => DropdownMenuItem(value: m, child: Text(m)))
              .toList(),
          onChanged: (v) => onChanged(v!),
        ),
      ),
    );
  }
}

// ── Bill Card ─────────────────────────────────────────────────────────────────

class _BillCard extends StatelessWidget {
  const _BillCard({required this.bill});

  final BillRecord bill;

  static const _statusMeta = {
    BillStatus.paid: (
      label: 'Paid',
      color: AppColors.success,
      icon: Icons.check_circle_rounded,
    ),
    BillStatus.unpaid: (
      label: 'Unpaid',
      color: AppColors.warning,
      icon: Icons.radio_button_unchecked_rounded,
    ),
    BillStatus.overdue: (
      label: 'Overdue',
      color: AppColors.error,
      icon: Icons.error_rounded,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = _statusMeta[bill.status]!;
    final color = meta.color as Color;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          /// Top row — consumer info + status badge
          Row(
            children: [
              /// Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  size: 22,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(width: 12),

              /// Name + meter
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.consumerName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bill.meterId,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              /// Status badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(meta.icon as IconData, size: 12, color: color),
                    const SizedBox(width: 4),
                    Text(
                      meta.label as String,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),

          const SizedBox(height: 12),

          /// Bottom row — amount, units, month, due date
          Row(
            children: [
              _BillDetail(
                icon: Icons.currency_rupee_rounded,
                label: 'Amount',
                value: 'Rs. ${bill.amount.toStringAsFixed(0)}',
                color: theme.colorScheme.primary,
              ),
              _BillDetail(
                icon: Icons.water_drop_rounded,
                label: 'Units',
                value: '${bill.unitsConsumed} kL',
                color: Colors.teal,
              ),
              _BillDetail(
                icon: Icons.calendar_month_rounded,
                label: 'Period',
                value: bill.month,
                color: Colors.indigo,
              ),
              _BillDetail(
                icon: Icons.event_rounded,
                label: 'Due',
                value:
                    '${bill.dueDate.day}/${bill.dueDate.month}/${bill.dueDate.year}',
                color: bill.status == BillStatus.overdue
                    ? AppColors.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BillDetail extends StatelessWidget {
  const _BillDetail({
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
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 11, color: color),
              const SizedBox(width: 3),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Header helpers ────────────────────────────────────────────────────────────

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      color: Colors.white.withValues(alpha: 0.3),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No bills found',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try selecting a different month',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
