// lib/app/comitee/features/finance/presentation/admin_finance_screen.dart

import 'package:water_bill_manager/app/app_core/widgets/page_heading.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_mapper.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_mapper.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/admin_finance_page_widgets/transaction_tab.dart';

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

  // No date/month/range filtering for now — just split by type and show
  // everything, most recent first.
  List<FinanceEntry> _filtered(TransactionType? type) {
    return _entries.where((e) => type == null || e.type == type).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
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

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    ref.listen(waterIncomeNotifierProvider, (previous, next) {
      next.whenData((page) {
        setState(() {
          _incomeEntries = page.items.map((i) => i.toFinanceEntry()).toList();
        });
      });
    });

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

    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      // The tabs rode along as the AppBar's `bottom`; with the bar gone they
      // sit directly under the heading, which is where they looked anyway.
      body: Column(
        children: [
          PageHeading(s.finance),
          TabBar(
            controller: _tabController,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurface.withValues(
              alpha: 0.55,
            ),
            indicatorColor: theme.colorScheme.primary,
            indicatorWeight: 3,
            tabs: [
              Tab(text: s.income),
              Tab(text: s.expense),
            ],
          ),
          Expanded(
            child: isInitialLoading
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
          ),
        ],
      ),
    );
  }
}
