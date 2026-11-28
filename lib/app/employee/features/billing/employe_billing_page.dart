import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/widgets/state_views.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

enum BillStatus { paid, unpaid, overdue }

class EmployeeBillRecord {
  const EmployeeBillRecord({
    required this.id,
    required this.consumerName,
    required this.meterId,
    required this.amount,
    required this.dueDate,
    required this.issuedDate,
    required this.status,
    required this.unitsConsumed,
    required this.month,
  });

  final String id;
  final String consumerName;
  final String meterId;
  final double amount;
  final DateTime dueDate;
  final DateTime issuedDate;
  final BillStatus status;
  final double unitsConsumed;
  final String month;
}

// ── Dummy Data ────────────────────────────────────────────────────────────────

final _dummyBills = [
  EmployeeBillRecord(
    id: 'B-001',
    consumerName: 'Sita Sharma',
    meterId: 'WB-00422',
    amount: 450,
    dueDate: DateTime(2025, 7, 15),
    issuedDate: DateTime(2025, 6, 1),
    status: BillStatus.paid,
    unitsConsumed: 18,
    month: 'June 2025',
  ),
  EmployeeBillRecord(
    id: 'B-002',
    consumerName: 'Hari Prasad',
    meterId: 'WB-00651',
    amount: 620,
    dueDate: DateTime(2025, 7, 15),
    issuedDate: DateTime(2025, 6, 1),
    status: BillStatus.unpaid,
    unitsConsumed: 25,
    month: 'June 2025',
  ),
  EmployeeBillRecord(
    id: 'B-003',
    consumerName: 'Ram Bahadur',
    meterId: 'WB-00318',
    amount: 380,
    dueDate: DateTime(2025, 7, 15),
    issuedDate: DateTime(2025, 6, 1),
    status: BillStatus.overdue,
    unitsConsumed: 15,
    month: 'June 2025',
  ),
  EmployeeBillRecord(
    id: 'B-004',
    consumerName: 'Gita Rai',
    meterId: 'WB-00209',
    amount: 510,
    dueDate: DateTime(2025, 6, 15),
    issuedDate: DateTime(2025, 5, 1),
    status: BillStatus.paid,
    unitsConsumed: 20,
    month: 'May 2025',
  ),
  EmployeeBillRecord(
    id: 'B-005',
    consumerName: 'Bishnu Karki',
    meterId: 'WB-00774',
    amount: 290,
    dueDate: DateTime(2025, 6, 15),
    issuedDate: DateTime(2025, 5, 1),
    status: BillStatus.paid,
    unitsConsumed: 11,
    month: 'May 2025',
  ),
  EmployeeBillRecord(
    id: 'B-006',
    consumerName: 'Kamala Thapa',
    meterId: 'WB-00103',
    amount: 700,
    dueDate: DateTime(2025, 5, 15),
    issuedDate: DateTime(2025, 4, 1),
    status: BillStatus.overdue,
    unitsConsumed: 28,
    month: 'April 2025',
  ),
];

// ── Page ──────────────────────────────────────────────────────────────────────

class EmployeeBillingPage extends StatefulWidget {
  const EmployeeBillingPage({super.key});

  @override
  State<EmployeeBillingPage> createState() => _EmployeeBillingPageState();
}

class _EmployeeBillingPageState extends State<EmployeeBillingPage> {
  final List<EmployeeBillRecord> _bills = List.from(_dummyBills);

  /// Search text, lowercased once on entry rather than per record.
  String _query = '';

  /// Bills matching [_query] — app-side only, over the list already held in
  /// memory. Searches the three things printed on a bill that someone would
  /// have to hand: who it is for, which meter, and which month.
  List<EmployeeBillRecord> get _visibleBills {
    if (_query.isEmpty) return _bills;
    return _bills
        .where(
          (b) =>
              b.consumerName.toLowerCase().contains(_query) ||
              b.meterId.toLowerCase().contains(_query) ||
              b.month.toLowerCase().contains(_query) ||
              b.id.toLowerCase().contains(_query),
        )
        .toList();
  }

  int get _paidCount => _bills.where((b) => b.status == BillStatus.paid).length;
  int get _unpaidCount =>
      _bills.where((b) => b.status == BillStatus.unpaid).length;
  int get _overdueCount =>
      _bills.where((b) => b.status == BillStatus.overdue).length;

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  (String label, Color color, IconData icon) _statusMeta(BillStatus s) =>
      switch (s) {
        BillStatus.paid => (
          'Paid',
          AppColors.success,
          Icons.check_circle_rounded,
        ),
        BillStatus.unpaid => (
          'Unpaid',
          AppColors.warning,
          Icons.radio_button_unchecked_rounded,
        ),
        BillStatus.overdue => ('Overdue', AppColors.error, Icons.error_rounded),
      };

  // Nothing calls this: the control that opened the sheet is no longer on
  // the page. Kept rather than deleted because _GenerateBillSheet below is
  // complete, working UI that would go with it. Wire it to a button, or
  // delete both together once bill generation has a permanent home.
  // ignore: unused_element
  void _openGenerateSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _GenerateBillSheet(
        onSubmit: (bill) => setState(() => _bills.insert(0, bill)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bills = _visibleBills;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            /// ── Header ────────────────────────────────────────────────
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
                    Text(
                      'Billing',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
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
                          Container(
                            width: 1,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _HeaderStat(
                            label: 'Unpaid',
                            value: '$_unpaidCount',
                            color: Colors.orangeAccent,
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _HeaderStat(
                            label: 'Overdue',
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

            /// ── Search ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                child: AppSearchField(
                  hintText: 'Search by consumer, meter or month',
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
              ),
            ),

            /// ── Section title + Generate button ───────────────────────
            // The count follows the filter, while the Paid/Unpaid/Overdue
            // stats in the header above do not: those are the totals for the
            // round, not a description of what is on screen.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Text(
                      '${bills.length} Bills',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),

            /// ── No matches ────────────────────────────────────────────
            // Names the query back: an empty list on its own reads as "there
            // are no bills" rather than "nothing matched what you typed".
            // scrollable: false because the CustomScrollView already handles
            // the drag — the scroll view inside would fight it.
            if (bills.isEmpty)
              SliverToBoxAdapter(
                child: AppEmptyView(
                  scrollable: false,
                  icon: Icons.search_off_rounded,
                  title: 'Nothing matches "$_query"',
                  message: 'Try a different consumer, meter or month',
                ),
              ),

            /// ── Bill List ─────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList.separated(
                itemCount: bills.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final b = bills[i];
                  final (label, color, icon) = _statusMeta(b.status);
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.outline.withValues(
                          alpha: 0.12,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        /// Top row
                        Row(
                          children: [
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.consumerName,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${b.meterId} · ${b.month}',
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
                                color: color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(icon, size: 12, color: color),
                                  const SizedBox(width: 4),
                                  Text(
                                    label,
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

                        const SizedBox(height: 10),
                        Divider(
                          height: 1,
                          color: theme.colorScheme.outline.withValues(
                            alpha: 0.1,
                          ),
                        ),
                        const SizedBox(height: 10),

                        /// Bottom detail row
                        Row(
                          children: [
                            _BillDetail(
                              icon: Icons.currency_rupee_rounded,
                              label: 'Amount',
                              value: 'Rs. ${b.amount.toStringAsFixed(0)}',
                              color: theme.colorScheme.primary,
                            ),
                            _BillDetail(
                              icon: Icons.water_drop_rounded,
                              label: 'Units',
                              value: '${b.unitsConsumed} kL',
                              color: Colors.teal,
                            ),
                            _BillDetail(
                              icon: Icons.calendar_today_rounded,
                              label: 'Issued',
                              value: _fmtDate(b.issuedDate),
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            _BillDetail(
                              icon: Icons.event_rounded,
                              label: 'Due',
                              value: _fmtDate(b.dueDate),
                              color: b.status == BillStatus.overdue
                                  ? AppColors.error
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bill Detail cell ──────────────────────────────────────────────────────────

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

// ── Header Stat ───────────────────────────────────────────────────────────────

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

// ── Generate Bill Bottom Sheet ────────────────────────────────────────────────

class _GenerateBillSheet extends StatefulWidget {
  const _GenerateBillSheet({required this.onSubmit});

  final ValueChanged<EmployeeBillRecord> onSubmit;

  @override
  State<_GenerateBillSheet> createState() => _GenerateBillSheetState();
}

class _GenerateBillSheetState extends State<_GenerateBillSheet> {
  final _prevReadingController = TextEditingController();
  final _currReadingController = TextEditingController();
  String? _selectedConsumerName;
  String? _selectedMeterId;

  String? _consumerError;
  String? _prevError;
  String? _currError;

  static const _ratePerUnit = 25.0; // Rs. per kL — adjust as needed

  static const _consumers = [
    {'name': 'Sita Sharma', 'id': 'WB-00422'},
    {'name': 'Hari Prasad', 'id': 'WB-00651'},
    {'name': 'Gita Rai', 'id': 'WB-00209'},
    {'name': 'Bishnu Karki', 'id': 'WB-00774'},
    {'name': 'Ram Bahadur', 'id': 'WB-00318'},
    {'name': 'Kamala Thapa', 'id': 'WB-00103'},
  ];

  double? get _units {
    final prev = double.tryParse(_prevReadingController.text.trim());
    final curr = double.tryParse(_currReadingController.text.trim());
    if (prev == null || curr == null || curr < prev) return null;
    return curr - prev;
  }

  double? get _amount => _units != null ? _units! * _ratePerUnit : null;

  @override
  void dispose() {
    _prevReadingController.dispose();
    _currReadingController.dispose();
    super.dispose();
  }

  void _submit() {
    final prev = double.tryParse(_prevReadingController.text.trim());
    final curr = double.tryParse(_currReadingController.text.trim());

    setState(() {
      _consumerError = _selectedConsumerName == null
          ? 'Please select a consumer'
          : null;
      _prevError = prev == null ? 'Enter previous reading' : null;
      _currError = curr == null
          ? 'Enter current reading'
          : (curr < (prev ?? 0))
          ? 'Must be greater than previous'
          : null;
    });

    if (_consumerError != null || _prevError != null || _currError != null) {
      return;
    }

    final now = DateTime.now();
    final bill = EmployeeBillRecord(
      id: 'B-${now.millisecondsSinceEpoch}',
      consumerName: _selectedConsumerName!,
      meterId: _selectedMeterId!,
      amount: _amount!,
      dueDate: DateTime(now.year, now.month + 1, 15),
      issuedDate: now,
      status: BillStatus.unpaid,
      unitsConsumed: _units!,
      month: '${_monthName(now.month)} ${now.year}',
    );

    Navigator.pop(context);
    widget.onSubmit(bill);
  }

  String _monthName(int m) => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][m - 1];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final units = _units;
    final amount = _amount;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        // padding.bottom clears the system navigation bar; viewInsets
        // alone only accounts for the keyboard.
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            24,
        top: 16,
        left: 16,
        right: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'Generate Bill',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            /// Consumer
            DropdownButtonFormField<String>(
              initialValue: _selectedConsumerName,
              decoration: InputDecoration(
                labelText: 'Consumer',
                prefixIcon: const Icon(Icons.person_rounded),
                errorText: _consumerError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: _consumers
                  .map(
                    (c) => DropdownMenuItem(
                      value: c['name'],
                      child: Text('${c['name']} · ${c['id']}'),
                    ),
                  )
                  .toList(),
              onChanged: (val) => setState(() {
                _selectedConsumerName = val;
                _selectedMeterId = _consumers.firstWhere(
                  (c) => c['name'] == val,
                )['id'];
                _consumerError = null;
              }),
            ),
            const SizedBox(height: 12),

            /// Readings row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _prevReadingController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _prevError = null),
                    decoration: InputDecoration(
                      labelText: 'Previous Reading',
                      errorText: _prevError,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _currReadingController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _currError = null),
                    decoration: InputDecoration(
                      labelText: 'Current Reading',
                      errorText: _currError,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            /// Live calculation card
            if (units != null && amount != null)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calculate_rounded,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${units.toStringAsFixed(1)} kL × Rs. $_ratePerUnit',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      'Rs. ${amount.toStringAsFixed(0)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            /// Submit
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Generate Bill'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

