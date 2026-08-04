// lib/app/comitee/features/finance/presentation/admin_finance_screen.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';

import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_mapper.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_mapper.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/admin_finance_page_widgets/summary_tab.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/admin_finance_page_widgets/transaction_tab.dart';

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

class AdminFinanceScreen extends ConsumerStatefulWidget {
  const AdminFinanceScreen({super.key});

  @override
  ConsumerState<AdminFinanceScreen> createState() => _AdminFinanceScreenState();
}

class _AdminFinanceScreenState extends ConsumerState<AdminFinanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<FinanceEntry> _incomeEntries = [];
  List<FinanceEntry> _expenseEntries = [];

  int? _selectedMonth;
  // Was hardcoded to 2025 — real converted dates land in the actual
  // current year, so this now reflects "today" instead of a fixed value.
  final int _selectedYear = DateTime.now().year;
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

  List<FinanceEntry> get _entries => [..._incomeEntries, ..._expenseEntries];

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

  Map<String, double> _breakdown(TransactionType type) {
    final map = <String, double>{};
    for (final e in _filtered(type)) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }

  List<MonthBar> get _chartData {
    // Was anchored to a hardcoded DateTime(2025, 6) — now anchored to the
    // actual current month, so the 6-month window tracks real data.
    final now = DateTime.now();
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
      return MonthBar(
        label: _months[month.month - 1].substring(0, 3),
        income: inc,
        expense: exp,
      );
    });
  }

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

  String _formattedDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    // Merge income into _incomeEntries whenever it (re)loads.
    ref.listen(waterIncomeNotifierProvider, (previous, next) {
      next.whenData((page) {
        setState(() {
          _incomeEntries = page.items.map((i) => i.toFinanceEntry()).toList();
        });
      });
    });

    // Merge expenses into _expenseEntries whenever it (re)loads.
    ref.listen(waterExpenseNotifierProvider, (previous, next) {
      next.whenData((page) {
        setState(() {
          _expenseEntries = page.items.map((e) => e.toFinanceEntry()).toList();
        });
      });
    });

    final incomeAsync = ref.watch(waterIncomeNotifierProvider);
    final expenseAsync = ref.watch(waterExpenseNotifierProvider);
    final isInitialLoading =
        (incomeAsync.isLoading && !incomeAsync.hasValue) ||
        (expenseAsync.isLoading && !expenseAsync.hasValue);
    final hasError = incomeAsync.hasError || expenseAsync.hasError;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.finance),
        centerTitle: false,
        elevation: 0,
        actions: [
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
          IconButton(
            icon: const Icon(Icons.date_range_rounded),
            tooltip: 'Filter by date range',
            onPressed: _pickDateRange,
          ),
          if (_selectedMonth != null || _dateRange != null)
            IconButton(
              icon: const Icon(Icons.filter_alt_off_rounded),
              tooltip: 'Clear filters',
              onPressed: _clearFilters,
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withValues(alpha: 0.55),
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: [
            Tab(text: s.summary),
            Tab(text: s.income),
            Tab(text: s.expense),
          ],
        ),
      ),
      body: isInitialLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 40,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text('Could not load finance data'),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        ref
                            .read(waterIncomeNotifierProvider.notifier)
                            .refresh();
                        ref
                            .read(waterExpenseNotifierProvider.notifier)
                            .refresh();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                SummaryTab(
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
                TransactionTab(
                  entries: _filtered(TransactionType.income),
                  type: TransactionType.income,
                  total: _total(TransactionType.income),
                  breakdown: _breakdown(TransactionType.income),
                ),
                TransactionTab(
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
