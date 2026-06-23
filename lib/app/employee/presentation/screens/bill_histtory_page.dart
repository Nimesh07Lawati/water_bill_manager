import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_colors.dart';

class BillHistoryPage extends StatefulWidget {
  const BillHistoryPage({super.key});

  @override
  State<BillHistoryPage> createState() => _BillHistoryPageState();
}

// Temporary model — replace with your real Freezed model later
class _BillRecord {
  final String customerName;
  final String meterNumber;
  final String billMonth;
  final double unitsUsed;
  final double totalAmount;
  final String status; // 'Paid' | 'Pending'

  const _BillRecord({
    required this.customerName,
    required this.meterNumber,
    required this.billMonth,
    required this.unitsUsed,
    required this.totalAmount,
    required this.status,
  });
}

// Dummy data — replace with repository call
final _dummyBills = [
  const _BillRecord(
    customerName: 'Raman Upanya',
    meterNumber: 'MTR-00123',
    billMonth: 'Chaitra 2080',
    unitsUsed: 620,
    totalAmount: 54.56,
    status: 'Paid',
  ),
  const _BillRecord(
    customerName: 'Sita Sharma',
    meterNumber: 'MTR-00456',
    billMonth: 'Falgun 2080',
    unitsUsed: 480,
    totalAmount: 42.24,
    status: 'Pending',
  ),
  const _BillRecord(
    customerName: 'Bikash Thapa',
    meterNumber: 'MTR-00789',
    billMonth: 'Magh 2080',
    unitsUsed: 710,
    totalAmount: 62.48,
    status: 'Paid',
  ),
  const _BillRecord(
    customerName: 'Anita Karki',
    meterNumber: 'MTR-00321',
    billMonth: 'Poush 2080',
    unitsUsed: 390,
    totalAmount: 34.32,
    status: 'Paid',
  ),
  const _BillRecord(
    customerName: 'Ramesh Gurung',
    meterNumber: 'MTR-00654',
    billMonth: 'Mangsir 2080',
    unitsUsed: 550,
    totalAmount: 48.40,
    status: 'Pending',
  ),
  const _BillRecord(
    customerName: 'Puja Shrestha',
    meterNumber: 'MTR-00987',
    billMonth: 'Kartik 2080',
    unitsUsed: 430,
    totalAmount: 37.84,
    status: 'Paid',
  ),
];

class _BillHistoryPageState extends State<BillHistoryPage> {
  String _selectedFilter = 'All'; // 'All' | 'Paid' | 'Pending'

  List<_BillRecord> get _filtered {
    if (_selectedFilter == 'All') return _dummyBills;
    return _dummyBills.where((b) => b.status == _selectedFilter).toList();
  }

  int get _paidCount => _dummyBills.where((b) => b.status == 'Paid').length;
  int get _pendingCount =>
      _dummyBills.where((b) => b.status == 'Pending').length;
  double get _totalCollected => _dummyBills
      .where((b) => b.status == 'Paid')
      .fold(0, (sum, b) => sum + b.totalAmount);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Bill History'), centerTitle: false),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Summary strip ──────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _StatChip(label: 'Total Bills', value: '${_dummyBills.length}'),
                const _VerticalDivider(),
                _StatChip(label: 'Paid', value: '$_paidCount'),
                const _VerticalDivider(),
                _StatChip(label: 'Pending', value: '$_pendingCount'),
                const _VerticalDivider(),
                _StatChip(
                  label: 'Collected',
                  value: 'Rs ${_totalCollected.toStringAsFixed(0)}',
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Filter chips ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['All', 'Paid', 'Pending'].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                    selectedColor: theme.colorScheme.primary.withOpacity(0.15),
                    checkmarkColor: theme.colorScheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.textTheme.bodySmall?.color,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          // ── Bill count label ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '${_filtered.length} bill${_filtered.length == 1 ? '' : 's'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ── List ───────────────────────────────────────────────
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 56,
                          color: theme.colorScheme.onSurface.withOpacity(0.2),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No bills found',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        _BillCard(bill: _filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Bill Card ──────────────────────────────────────────────────────────────────

class _BillCard extends StatelessWidget {
  final _BillRecord bill;
  const _BillCard({required this.bill});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPaid = bill.status == 'Paid';
    final statusColor = isPaid ? AppColors.success : AppColors.warning;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // TODO: navigate to bill detail
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Status icon
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isPaid ? Icons.check_circle_outline : Icons.pending_outlined,
                  color: statusColor,
                  size: 24,
                ),
              ),

              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.customerName,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${bill.billMonth}  ·  ${bill.meterNumber}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withOpacity(
                          0.55,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _PillBadge(label: bill.status, color: statusColor),
                        const SizedBox(width: 8),
                        Text(
                          '${bill.unitsUsed.toStringAsFixed(0)} L',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Amount
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rs ${bill.totalAmount.toStringAsFixed(2)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 13,
                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.3),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Small helpers ──────────────────────────────────────────────────────────────

class _PillBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _PillBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.75),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      color: Colors.white.withOpacity(0.25),
    );
  }
}
