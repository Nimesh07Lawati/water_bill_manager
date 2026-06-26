import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';

// ── Models ────────────────────────────────────────────────────────────────────

enum TransactionType { income, expense }

class FinanceEntry {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final String? note;

  const FinanceEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.type,
    this.note,
  });
}

// ── Stub data ─────────────────────────────────────────────────────────────────

final _incomeCategories = [
  'Water Bill',
  'Connection Fee',
  'Reconnection Fee',
  'Fine',
  'Other',
];
final _expenseCategories = [
  'Staff Salary',
  'Pipe Repair',
  'Equipment',
  'Office',
  'Operation',
  'Other',
];

final List<FinanceEntry> _stubEntries = [
  FinanceEntry(
    id: 'I1',
    title: 'Water Bill Collection',
    category: 'Water Bill',
    amount: 45200,
    date: DateTime(2025, 6, 28),
    type: TransactionType.income,
  ),
  FinanceEntry(
    id: 'I2',
    title: 'New Connection Fee',
    category: 'Connection Fee',
    amount: 8000,
    date: DateTime(2025, 6, 22),
    type: TransactionType.income,
  ),
  FinanceEntry(
    id: 'I3',
    title: 'Reconnection — WB-424',
    category: 'Reconnection Fee',
    amount: 1200,
    date: DateTime(2025, 6, 18),
    type: TransactionType.income,
  ),
  FinanceEntry(
    id: 'I4',
    title: 'Late Payment Fine',
    category: 'Fine',
    amount: 3500,
    date: DateTime(2025, 6, 10),
    type: TransactionType.income,
  ),
  FinanceEntry(
    id: 'I5',
    title: 'Water Bill Collection',
    category: 'Water Bill',
    amount: 38000,
    date: DateTime(2025, 5, 30),
    type: TransactionType.income,
  ),
  FinanceEntry(
    id: 'I6',
    title: 'Connection Fee',
    category: 'Connection Fee',
    amount: 4000,
    date: DateTime(2025, 5, 14),
    type: TransactionType.income,
  ),
  FinanceEntry(
    id: 'E1',
    title: 'Staff Salaries — June',
    category: 'Staff Salary',
    amount: 24000,
    date: DateTime(2025, 6, 25),
    type: TransactionType.expense,
  ),
  FinanceEntry(
    id: 'E2',
    title: 'Pipe Repair — Damak-3',
    category: 'Pipe Repair',
    amount: 7800,
    date: DateTime(2025, 6, 20),
    type: TransactionType.expense,
  ),
  FinanceEntry(
    id: 'E3',
    title: 'Office Supplies',
    category: 'Office',
    amount: 1400,
    date: DateTime(2025, 6, 12),
    type: TransactionType.expense,
  ),
  FinanceEntry(
    id: 'E4',
    title: 'Generator Fuel',
    category: 'Operation',
    amount: 3200,
    date: DateTime(2025, 6, 8),
    type: TransactionType.expense,
  ),
  FinanceEntry(
    id: 'E5',
    title: 'Staff Salaries — May',
    category: 'Staff Salary',
    amount: 24000,
    date: DateTime(2025, 5, 25),
    type: TransactionType.expense,
  ),
  FinanceEntry(
    id: 'E6',
    title: 'Valve Replacement',
    category: 'Equipment',
    amount: 5500,
    date: DateTime(2025, 5, 10),
    type: TransactionType.expense,
  ),
];

// ── Month option ──────────────────────────────────────────────────────────────

const _months = [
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
];

// ── Screen ────────────────────────────────────────────────────────────────────

class AdminFinanceScreen extends ConsumerStatefulWidget {
  const AdminFinanceScreen({super.key});

  @override
  ConsumerState<AdminFinanceScreen> createState() => _AdminFinanceScreenState();
}

class _AdminFinanceScreenState extends ConsumerState<AdminFinanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<FinanceEntry> _entries = List.from(_stubEntries);

  // Filter state
  int? _selectedMonth; // null = all months
  final int _selectedYear = 2025;
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Filtering ─────────────────────────────────────────────────────────────

  List<FinanceEntry> _filtered(TransactionType? type) {
    return _entries.where((e) {
      if (type != null && e.type != type) return false;
      if (_dateRange != null) {
        return !e.date.isBefore(_dateRange!.start) &&
            !e.date.isAfter(_dateRange!.end);
      }
      if (_selectedMonth != null) {
        return e.date.year == _selectedYear && e.date.month == _selectedMonth;
      }
      return e.date.year == _selectedYear;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  double _total(TransactionType type) =>
      _filtered(type).fold(0, (sum, e) => sum + e.amount);

  // ── Category breakdown ────────────────────────────────────────────────────

  Map<String, double> _breakdown(TransactionType type) {
    final map = <String, double>{};
    for (final e in _filtered(type)) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    final sorted = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted);
  }

  // ── Monthly chart data (last 6 months) ───────────────────────────────────

  List<_MonthBar> get _chartData {
    final now = DateTime(2025, 6);
    return List.generate(6, (i) {
      final month = DateTime(now.year, now.month - 5 + i);
      double inc = 0, exp = 0;
      for (final e in _entries) {
        if (e.date.year == month.year && e.date.month == month.month) {
          if (e.type == TransactionType.income) {
            inc += e.amount;
          } else {
            exp += e.amount;
          }
        }
      }
      return _MonthBar(
        label: _months[month.month - 1].substring(0, 3),
        income: inc,
        expense: exp,
      );
    });
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
    );
    if (picked != null) {
      setState(() {
        _dateRange = picked;
        _selectedMonth = null;
      });
    }
  }

  void _clearFilters() => setState(() {
    _selectedMonth = null;
    _dateRange = null;
  });

  void _openAddEntry(TransactionType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddEntrySheet(
        type: type,
        categories: type == TransactionType.income
            ? _incomeCategories
            : _expenseCategories,
        onAdd: (entry) => setState(() => _entries.insert(0, entry)),
      ),
    );
  }

  String _formattedDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.finance),
        centerTitle: false,
        elevation: 0,
        actions: [
          /// Month picker
          PopupMenuButton<int?>(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: 'Filter by month',
            onSelected: (val) => setState(() {
              _selectedMonth = val;
              _dateRange = null;
            }),
            itemBuilder: (_) => [
              const PopupMenuItem(value: null, child: Text('All months')),
              ...List.generate(
                12,
                (i) => PopupMenuItem(value: i + 1, child: Text(_months[i])),
              ),
            ],
          ),

          /// Date range picker
          IconButton(
            icon: const Icon(Icons.date_range_rounded),
            tooltip: 'Filter by date range',
            onPressed: _pickDateRange,
          ),

          /// Clear filters
          if (_selectedMonth != null || _dateRange != null)
            IconButton(
              icon: const Icon(Icons.filter_alt_off_rounded),
              tooltip: 'Clear filters',
              onPressed: _clearFilters,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: s.summary),
            Tab(text: s.income),
            Tab(text: s.expense),
          ],
        ),
      ),

      floatingActionButton: _tabController.index == 1
          ? FloatingActionButton.extended(
              onPressed: () => _openAddEntry(TransactionType.income),
              icon: const Icon(Icons.add_rounded),
              label: Text(s.addIncome),
              backgroundColor: const Color(0xFF2E7D32),
            )
          : _tabController.index == 2
          ? FloatingActionButton.extended(
              onPressed: () => _openAddEntry(TransactionType.expense),
              icon: const Icon(Icons.add_rounded),
              label: Text(s.addExpense),
              backgroundColor: const Color(0xFFC62828),
            )
          : null,

      body: TabBarView(
        controller: _tabController,
        children: [
          _SummaryTab(
            income: _total(TransactionType.income),
            expense: _total(TransactionType.expense),
            chartData: _chartData,
            incomeBreakdown: _breakdown(TransactionType.income),
            expenseBreakdown: _breakdown(TransactionType.expense),
            activeFilter: _dateRange != null
                ? '${_formattedDate(_dateRange!.start)} – ${_formattedDate(_dateRange!.end)}'
                : _selectedMonth != null
                ? '${_months[_selectedMonth! - 1]} $_selectedYear'
                : 'Year $_selectedYear',
          ),
          _TransactionTab(
            entries: _filtered(TransactionType.income),
            type: TransactionType.income,
            total: _total(TransactionType.income),
            breakdown: _breakdown(TransactionType.income),
          ),
          _TransactionTab(
            entries: _filtered(TransactionType.expense),
            type: TransactionType.expense,
            total: _total(TransactionType.expense),
            breakdown: _breakdown(TransactionType.expense),
          ),
        ],
      ),
    );
  }
}

// ── Summary Tab ───────────────────────────────────────────────────────────────

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({
    required this.income,
    required this.expense,
    required this.chartData,
    required this.incomeBreakdown,
    required this.expenseBreakdown,
    required this.activeFilter,
  });

  final double income;
  final double expense;
  final List<_MonthBar> chartData;
  final Map<String, double> incomeBreakdown;
  final Map<String, double> expenseBreakdown;
  final String activeFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final net = income - expense;
    final isProfit = net >= 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ── Filter label ────────────────────────────────────────────────
          Row(
            children: [
              const Icon(Icons.filter_list_rounded, size: 14),
              const SizedBox(width: 6),
              Text(
                activeFilter,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          /// ── Net Balance Hero ─────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isProfit
                    ? [const Color(0xFF1B5E20), const Color(0xFF388E3C)]
                    : [const Color(0xFF7F0000), const Color(0xFFC62828)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Net Balance',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rs. ${net.abs().toStringAsFixed(0)}',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isProfit
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 14,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isProfit ? 'Surplus' : 'Deficit',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _NetStat(
                        label: 'Total Income',
                        value: 'Rs. ${income.toStringAsFixed(0)}',
                        icon: Icons.arrow_upward_rounded,
                        color: Colors.greenAccent.shade200,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: Colors.white24,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    Expanded(
                      child: _NetStat(
                        label: 'Total Expense',
                        value: 'Rs. ${expense.toStringAsFixed(0)}',
                        icon: Icons.arrow_downward_rounded,
                        color: Colors.redAccent.shade100,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          /// ── Bar Chart ───────────────────────────────────────────────────
          Text(
            '6-Month Overview',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _BarChart(data: chartData),

          const SizedBox(height: 24),

          /// ── Income Breakdown ─────────────────────────────────────────────
          if (incomeBreakdown.isNotEmpty) ...[
            _BreakdownSection(
              title: 'Income Breakdown',
              breakdown: incomeBreakdown,
              total: income,
              color: const Color(0xFF2E7D32),
            ),
            const SizedBox(height: 20),
          ],

          /// ── Expense Breakdown ────────────────────────────────────────────
          if (expenseBreakdown.isNotEmpty)
            _BreakdownSection(
              title: 'Expense Breakdown',
              breakdown: expenseBreakdown,
              total: expense,
              color: const Color(0xFFC62828),
            ),
        ],
      ),
    );
  }
}

class _NetStat extends StatelessWidget {
  const _NetStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ── Bar Chart ─────────────────────────────────────────────────────────────────

class _MonthBar {
  final String label;
  final double income;
  final double expense;
  const _MonthBar({
    required this.label,
    required this.income,
    required this.expense,
  });
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.data});

  final List<_MonthBar> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxVal = data.fold<double>(
      0,
      (m, b) => [m, b.income, b.expense].reduce((a, b) => a > b ? a : b),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          /// Legend
          Row(
            children: [
              _LegendDot(color: const Color(0xFF2E7D32), label: 'Income'),
              const SizedBox(width: 16),
              _LegendDot(color: const Color(0xFFC62828), label: 'Expense'),
            ],
          ),
          const SizedBox(height: 16),

          /// Bars
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.map((bar) {
                final incH = maxVal == 0 ? 0.0 : (bar.income / maxVal) * 120;
                final expH = maxVal == 0 ? 0.0 : (bar.expense / maxVal) * 120;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _Bar(height: incH, color: const Color(0xFF2E7D32)),
                          const SizedBox(width: 3),
                          _Bar(height: expH, color: const Color(0xFFC62828)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        bar.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeOut,
    width: 12,
    height: height.clamp(2.0, 120.0),
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
    ),
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}

// ── Breakdown Section ─────────────────────────────────────────────────────────

class _BreakdownSection extends StatelessWidget {
  const _BreakdownSection({
    required this.title,
    required this.breakdown,
    required this.total,
    required this.color,
  });

  final String title;
  final Map<String, double> breakdown;
  final double total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.12),
            ),
          ),
          child: Column(
            children: breakdown.entries.map((entry) {
              final pct = total == 0 ? 0.0 : entry.value / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          'Rs. ${entry.value.toStringAsFixed(0)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 36,
                          child: Text(
                            '${(pct * 100).toStringAsFixed(0)}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 6,
                        backgroundColor: color.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ── Transaction Tab (Income / Expense) ────────────────────────────────────────

class _TransactionTab extends StatelessWidget {
  const _TransactionTab({
    required this.entries,
    required this.type,
    required this.total,
    required this.breakdown,
  });

  final List<FinanceEntry> entries;
  final TransactionType type;
  final double total;
  final Map<String, double> breakdown;

  Color get _color => type == TransactionType.income
      ? const Color(0xFF2E7D32)
      : const Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ── Total card ─────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _color.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    type == TransactionType.income
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: _color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type == TransactionType.income
                          ? 'Total Income'
                          : 'Total Expense',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rs. ${total.toStringAsFixed(0)}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _color,
                      ),
                    ),
                    Text(
                      '${entries.length} transactions',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// ── Breakdown ─────────────────────────────────────────────────
          if (breakdown.isNotEmpty) ...[
            _BreakdownSection(
              title: 'By Category',
              breakdown: breakdown,
              total: total,
              color: _color,
            ),
            const SizedBox(height: 20),
          ],

          /// ── Entries list ───────────────────────────────────────────────
          Text(
            'Transactions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (entries.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_rounded,
                      size: 48,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No transactions found',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: entries.asMap().entries.map((entry) {
                  final isLast = entry.key == entries.length - 1;
                  return _EntryTile(
                    entry: entry.value,
                    color: _color,
                    isLast: isLast,
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Entry Tile ────────────────────────────────────────────────────────────────

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.color,
    required this.isLast,
  });

  final FinanceEntry entry;
  final Color color;
  final bool isLast;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1].substring(0, 3)} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  entry.type == TransactionType.income
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  size: 18,
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            entry.category,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: color,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _fmt(entry.date),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                'Rs. ${entry.amount.toStringAsFixed(0)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
      ],
    );
  }
}

// ── Add Entry Sheet ───────────────────────────────────────────────────────────

class _AddEntrySheet extends StatefulWidget {
  const _AddEntrySheet({
    required this.type,
    required this.categories,
    required this.onAdd,
  });

  final TransactionType type;
  final List<String> categories;
  final void Function(FinanceEntry) onAdd;

  @override
  State<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<_AddEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  Color get _color => widget.type == TransactionType.income
      ? const Color(0xFF2E7D32)
      : const Color(0xFFC62828);

  String get _typeLabel =>
      widget.type == TransactionType.income ? 'Income' : 'Expense';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600)); // TODO: real API

    final entry = FinanceEntry(
      id: '${widget.type.name[0].toUpperCase()}${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      category: _selectedCategory!,
      amount: double.parse(_amountCtrl.text.trim()),
      date: _selectedDate,
      type: widget.type,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );

    widget.onAdd(entry);
    if (mounted) Navigator.pop(context);
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        left: 20,
        right: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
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
              const SizedBox(height: 20),

              /// Title
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      widget.type == TransactionType.income
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      color: _color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Add $_typeLabel',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              /// Title field
              _FormLabel(label: 'Title'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleCtrl,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Title is required'
                    : null,
                decoration: _inputDeco(
                  'e.g. Water Bill Collection',
                  Icons.title_rounded,
                ),
              ),
              const SizedBox(height: 14),

              /// Amount
              _FormLabel(label: 'Amount (Rs.)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Amount is required';
                  }
                  if (double.tryParse(v.trim()) == null) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
                decoration: _inputDeco('e.g. 5000', Icons.payments_rounded),
              ),
              const SizedBox(height: 14),

              /// Category
              _FormLabel(label: 'Category'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                hint: const Text('Select category'),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.category_rounded, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
                items: widget.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
              ),
              const SizedBox(height: 14),

              /// Date picker
              _FormLabel(label: 'Date'),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.5),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _fmtDate(_selectedDate),
                        style: theme.textTheme.bodyMedium,
                      ),
                      const Spacer(),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              /// Note (optional)
              _FormLabel(label: 'Note (optional)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _noteCtrl,
                maxLines: 2,
                decoration: _inputDeco('Add a note…', Icons.notes_rounded),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _color,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text('Save $_typeLabel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, size: 20),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}
