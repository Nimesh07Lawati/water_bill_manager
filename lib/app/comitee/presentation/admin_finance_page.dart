import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/comitee/presentation/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/admin_finance_page_widgets/add_entry_sheet.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/admin_finance_page_widgets/summary_tab.dart';
import 'package:water_bill_manager/app/comitee/presentation/widgets/admin_finance_page_widgets/transaction_tab.dart';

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

final List<FinanceEntry> _stubEntries = [/* ...unchanged... */];

class AdminFinanceScreen extends ConsumerStatefulWidget {
  const AdminFinanceScreen({super.key});
  @override
  ConsumerState<AdminFinanceScreen> createState() => _AdminFinanceScreenState();
}

class _AdminFinanceScreenState extends ConsumerState<AdminFinanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<FinanceEntry> _entries = List.from(_stubEntries);
  int? _selectedMonth;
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

  List<FinanceEntry> _filtered(TransactionType? type) {
    return _entries.where((e) {
      if (type != null && e.type != type) return false;
      if (_dateRange != null)
        return !e.date.isBefore(_dateRange!.start) &&
            !e.date.isAfter(_dateRange!.end);
      if (_selectedMonth != null)
        return e.date.year == _selectedYear && e.date.month == _selectedMonth;
      return e.date.year == _selectedYear;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  double _total(TransactionType type) =>
      _filtered(type).fold(0, (sum, e) => sum + e.amount);

  Map<String, double> _breakdown(TransactionType type) {
    final map = <String, double>{};
    for (final e in _filtered(type))
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    return Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }

  List<MonthBar> get _chartData {
    final now = DateTime(2025, 6);
    return List.generate(6, (i) {
      final month = DateTime(now.year, now.month - 5 + i);
      double inc = 0, exp = 0;
      for (final e in _entries) {
        if (e.date.year == month.year && e.date.month == month.month) {
          if (e.type == TransactionType.income)
            inc += e.amount;
          else
            exp += e.amount;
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
    if (picked != null)
      setState(() {
        _dateRange = picked;
        _selectedMonth = null;
      });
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
      builder: (_) => AddEntrySheet(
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

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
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
