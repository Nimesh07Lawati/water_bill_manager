import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/widgets/state_views.dart';

// ── Model ─────────────────────────────────────────────────────────────────────

enum PaymentMethod { cash, online, cheque }

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.consumerName,
    required this.meterId,
    required this.amount,
    required this.date,
    required this.method,
    this.note,
  });

  final String id;
  final String consumerName;
  final String meterId;
  final double amount;
  final DateTime date;
  final PaymentMethod method;
  final String? note;
}

// ── Dummy Data ────────────────────────────────────────────────────────────────

final _dummyPayments = [
  PaymentRecord(
    id: 'P-001',
    consumerName: 'Sita Sharma',
    meterId: 'WB-00422',
    amount: 450,
    date: DateTime(2025, 6, 14),
    method: PaymentMethod.cash,
  ),
  PaymentRecord(
    id: 'P-002',
    consumerName: 'Hari Prasad',
    meterId: 'WB-00651',
    amount: 620,
    date: DateTime(2025, 6, 13),
    method: PaymentMethod.online,
    note: 'eSewa transfer',
  ),
  PaymentRecord(
    id: 'P-003',
    consumerName: 'Gita Rai',
    meterId: 'WB-00209',
    amount: 510,
    date: DateTime(2025, 6, 12),
    method: PaymentMethod.cash,
  ),
  PaymentRecord(
    id: 'P-004',
    consumerName: 'Bishnu Karki',
    meterId: 'WB-00774',
    amount: 290,
    date: DateTime(2025, 6, 10),
    method: PaymentMethod.cheque,
    note: 'Cheque #00341',
  ),
  PaymentRecord(
    id: 'P-005',
    consumerName: 'Ram Bahadur',
    meterId: 'WB-00318',
    amount: 380,
    date: DateTime(2025, 6, 8),
    method: PaymentMethod.cash,
  ),
  PaymentRecord(
    id: 'P-006',
    consumerName: 'Kamala Thapa',
    meterId: 'WB-00103',
    amount: 700,
    date: DateTime(2025, 6, 5),
    method: PaymentMethod.online,
    note: 'Khalti',
  ),
];

// ── Page ──────────────────────────────────────────────────────────────────────

class EmployeePaymentPage extends StatefulWidget {
  const EmployeePaymentPage({super.key});

  @override
  State<EmployeePaymentPage> createState() => _EmployeePaymentPageState();
}

class _EmployeePaymentPageState extends State<EmployeePaymentPage> {
  final List<PaymentRecord> _payments = List.from(_dummyPayments);

  /// Search text, lowercased once on entry rather than per record.
  String _query = '';

  /// Payments matching [_query] — app-side only, over the list already held
  /// in memory. The method label is searchable alongside the record fields,
  /// so typing "cash" or "cheque" narrows to that tender.
  List<PaymentRecord> get _visiblePayments {
    if (_query.isEmpty) return _payments;
    return _payments.where((p) {
      return p.consumerName.toLowerCase().contains(_query) ||
          p.meterId.toLowerCase().contains(_query) ||
          p.id.toLowerCase().contains(_query) ||
          _methodLabel(p.method).toLowerCase().contains(_query) ||
          (p.note?.toLowerCase().contains(_query) ?? false);
    }).toList();
  }

  double get _todayTotal => _payments
      .where((p) {
        final now = DateTime.now();
        return p.date.year == now.year &&
            p.date.month == now.month &&
            p.date.day == now.day;
      })
      .fold(0, (sum, p) => sum + p.amount);

  double get _monthTotal => _payments.fold(0, (sum, p) => sum + p.amount);

  String _methodLabel(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => 'Cash',
    PaymentMethod.online => 'Online',
    PaymentMethod.cheque => 'Cheque',
  };

  Color _methodColor(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => AppColors.success,
    PaymentMethod.online => Colors.indigo,
    PaymentMethod.cheque => Colors.teal,
  };

  IconData _methodIcon(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => Icons.payments_rounded,
    PaymentMethod.online => Icons.phone_android_rounded,
    PaymentMethod.cheque => Icons.receipt_rounded,
  };

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  // Nothing calls this: the control that opened the sheet is no longer on
  // the page. Kept rather than deleted because _RecordPaymentSheet below is
  // complete, working UI that would go with it. Wire it to a button, or
  // delete both together once recording a payment has a permanent home.
  // ignore: unused_element
  void _openRecordSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _RecordPaymentSheet(
        onSubmit: (record) {
          setState(() => _payments.insert(0, record));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final payments = _visiblePayments;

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
                      'Payments',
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
                            label: "Today's Collection",
                            value: 'Rs. ${_todayTotal.toStringAsFixed(0)}',
                            color: Colors.greenAccent,
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _HeaderStat(
                            label: 'Month Total',
                            value: 'Rs. ${_monthTotal.toStringAsFixed(0)}',
                            color: Colors.amberAccent,
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _HeaderStat(
                            label: 'Records',
                            value: '${_payments.length}',
                            color: Colors.lightBlueAccent,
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
                  hintText: 'Search by consumer, meter or method',
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
              ),
            ),

            /// ── Section title + Record button ──────────────────────
            // The match count appears only while searching; the collection
            // totals in the header above always cover every record, since
            // they are the money taken, not a description of this list.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Text(
                      'Payment History',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    if (_query.isNotEmpty)
                      Text(
                        '${payments.length} of ${_payments.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            /// ── No matches ────────────────────────────────────────────
            // Names the query back: an empty list on its own reads as "no
            // payments were taken" rather than "nothing matched what you
            // typed". scrollable: false because the CustomScrollView already
            // handles the drag.
            if (payments.isEmpty)
              SliverToBoxAdapter(
                child: AppEmptyView(
                  scrollable: false,
                  icon: Icons.search_off_rounded,
                  title: 'Nothing matches "$_query"',
                  message: 'Try a different consumer, meter or method',
                ),
              ),

            /// ── List ──────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList.separated(
                itemCount: payments.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final p = payments[i];
                  final color = _methodColor(p.method);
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
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _methodIcon(p.method),
                            size: 22,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.consumerName,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    p.meterId,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _methodLabel(p.method),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: color,
                                            fontSize: 10,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              if (p.note != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  p.note!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Rs. ${p.amount.toStringAsFixed(0)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _fmtDate(p.date),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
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
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ── Record Payment Bottom Sheet ───────────────────────────────────────────────

class _RecordPaymentSheet extends StatefulWidget {
  const _RecordPaymentSheet({required this.onSubmit});

  final ValueChanged<PaymentRecord> onSubmit;

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedConsumerName;
  String? _selectedMeterId;
  PaymentMethod _method = PaymentMethod.cash;

  String? _amountError;
  String? _consumerError;

  static const _consumers = [
    {'name': 'Sita Sharma', 'id': 'WB-00422'},
    {'name': 'Hari Prasad', 'id': 'WB-00651'},
    {'name': 'Gita Rai', 'id': 'WB-00209'},
    {'name': 'Bishnu Karki', 'id': 'WB-00774'},
    {'name': 'Ram Bahadur', 'id': 'WB-00318'},
    {'name': 'Kamala Thapa', 'id': 'WB-00103'},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _consumerError = _selectedConsumerName == null
          ? 'Please select a consumer'
          : null;
      _amountError = _amountController.text.trim().isEmpty
          ? 'Enter amount'
          : double.tryParse(_amountController.text.trim()) == null
          ? 'Invalid amount'
          : null;
    });

    if (_consumerError != null || _amountError != null) return;

    final record = PaymentRecord(
      id: 'P-${DateTime.now().millisecondsSinceEpoch}',
      consumerName: _selectedConsumerName!,
      meterId: _selectedMeterId!,
      amount: double.parse(_amountController.text.trim()),
      date: DateTime.now(),
      method: _method,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    Navigator.pop(context);
    widget.onSubmit(record);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
            'Record Payment',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          /// Consumer dropdown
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
            onChanged: (val) {
              setState(() {
                _selectedConsumerName = val;
                _selectedMeterId = _consumers.firstWhere(
                  (c) => c['name'] == val,
                )['id'];
                _consumerError = null;
              });
            },
          ),
          const SizedBox(height: 12),

          /// Amount
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() => _amountError = null),
            decoration: InputDecoration(
              labelText: 'Amount (Rs.)',
              prefixIcon: const Icon(Icons.currency_rupee_rounded),
              errorText: _amountError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),

          /// Payment method chips
          Text(
            'Payment Method',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: PaymentMethod.values.map((m) {
              final isSelected = _method == m;
              final label = switch (m) {
                PaymentMethod.cash => 'Cash',
                PaymentMethod.online => 'Online',
                PaymentMethod.cheque => 'Cheque',
              };
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _method = m),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary.withValues(alpha: 0.1)
                            : theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline.withValues(
                                  alpha: 0.2,
                                ),
                        ),
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          /// Note
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
              labelText: 'Note (optional)',
              prefixIcon: const Icon(Icons.notes_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
              child: const Text('Record Payment'),
            ),
          ),
        ],
      ),
    );
  }
}
