// lib/app/comitee/features/finance/presentation/admin_finance_screen.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_mapper.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_mapper.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_notifier.dart';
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
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(waterIncomeNotifierProvider.notifier).refresh();
      ref.read(waterExpenseNotifierProvider.notifier).refresh();
    });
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

        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withValues(alpha: 0.55),
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: [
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
