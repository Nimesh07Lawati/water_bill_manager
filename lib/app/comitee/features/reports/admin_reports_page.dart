import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/bill_collection_report.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/consumer_report.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/meter_reading_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/annual_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/expense_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/income_report.dart';
// Real household data for the consumer picker.
import 'package:water_bill_manager/app/employee/data/model/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/presentation/notifiers/house_hold_list_provider.dart';

enum ReportType {
  consumer,
  billCollection,
  income,
  expense,
  annualSummary,
  meterReadings,
}

class AdminReportScreen extends ConsumerStatefulWidget {
  const AdminReportScreen({super.key});

  @override
  ConsumerState<AdminReportScreen> createState() => _AdminReportScreenState();
}

class _AdminReportScreenState extends ConsumerState<AdminReportScreen> {
  ReportType _selectedType = ReportType.billCollection;

  DateTimeRange? _dateRange;
  String? _selectedConsumerId;
  String? _selectedConsumerName;

  bool _isLoading = false;

  // ── Report type config ────────────────────────────────────────────────────
  // NOTE: labelKeys 'consumerStatement', 'dueReport', and 'dueDetails' are
  // handled with literal strings in _reportLabel (no AppStrings entries
  // exist for them yet) — add getters to AppStrings and swap these back to
  // `s.xxx` if you want them localized.

  static const _reportTypes = [
    (
      type: ReportType.billCollection,
      labelKey: 'dueReport',
      icon: Icons.receipt_long_rounded,
      color: Colors.teal,
    ),
    (
      type: ReportType.income,
      labelKey: 'income',
      icon: Icons.trending_up_rounded,
      color: Color(0xFF2E7D32),
    ),
    (
      type: ReportType.expense,
      labelKey: 'expense',
      icon: Icons.trending_down_rounded,
      color: Color(0xFFC62828),
    ),
    (
      type: ReportType.annualSummary,
      labelKey: 'annualSummary',
      icon: Icons.bar_chart_rounded,
      color: Colors.indigo,
    ),
    (
      type: ReportType.consumer,
      labelKey: 'consumerStatement',
      icon: Icons.people_rounded,
      color: Colors.purple,
    ),
    (
      type: ReportType.meterReadings,
      labelKey: 'dueDetails',
      icon: Icons.fact_check_rounded,
      color: Colors.blueGrey,
    ),
  ];

  // ── Helpers ───────────────────────────────────────────────────────────────

  bool get _needsConsumerFilter =>
      _selectedType == ReportType.consumer ||
      _selectedType == ReportType.billCollection ||
      _selectedType == ReportType.meterReadings;

  String _reportLabel(String key, AppStrings s) {
    return switch (key) {
      'dueReport' => 'Due Report',
      'income' => s.incomeReport,
      'expense' => s.expenseReport,
      'annualSummary' => s.annualSummaryReport,
      'consumerStatement' => 'Consumer Statement',
      'dueDetails' => 'Due Details',
      _ => key,
    };
  }

  Color _activeColor() =>
      _reportTypes.firstWhere((r) => r.type == _selectedType).color;

  IconData _activeIcon() =>
      _reportTypes.firstWhere((r) => r.type == _selectedType).icon;

  String _formattedDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// Returns the correct preview widget for the selected report type
  Widget _buildPreview() {
    return switch (_selectedType) {
      ReportType.billCollection => BillCollectionReportPreview(
        houseHoldId: _selectedConsumerId,
      ),
      ReportType.income => const IncomeReportPreview(),
      ReportType.expense => const ExpenseReportPreview(),
      ReportType.annualSummary => const AnnualSummaryReportPreview(),
      ReportType.consumer => ConsumerReportPreview(
        houseHoldId: _selectedConsumerId,
      ),
      ReportType.meterReadings => MeterReadingsReportPreview(
        houseHoldId: _selectedConsumerId,
      ),
    };
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange:
          _dateRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
      builder: (context, child) =>
          Theme(data: Theme.of(context), child: child!),
    );
    if (picked != null) setState(() => _dateRange = picked);
  }

  Future<void> _pickConsumer() async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _ConsumerPickerSheet(),
    );
    if (result == null) {
      // Sheet was dismissed (e.g. swiped away) without picking anything —
      // leave the current selection untouched.
      return;
    }
    setState(() {
      // Empty id is the "All Consumers" sentinel (see _ConsumerPickerSheet).
      final id = result['id'];
      _selectedConsumerId = (id == null || id.isEmpty) ? null : id;
      _selectedConsumerName = (id == null || id.isEmpty)
          ? null
          : result['name'];
    });
  }

  Future<void> _generateReport({required bool isPrint}) async {
    if (_dateRange == null) {
      _showSnack('Please select a date range');
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);

    if (!mounted) return;
    _showSnack(isPrint ? 'Sending to printer…' : 'Downloading PDF…');
  }

  void _showSnack(String msg) {
    SnackbarService.showTop(context, msg);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final activeColor = _activeColor();

    return Scaffold(
      appBar: AppBar(title: Text(s.reports), centerTitle: false, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ── Report Type Selector ──────────────────────────────────────
            Text(
              s.reportType,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.3,
              children: _reportTypes.map((r) {
                final isSelected = _selectedType == r.type;
                final label = _reportLabel(r.labelKey, s);
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedType = r.type;
                    _selectedConsumerId = null;
                    _selectedConsumerName = null;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? r.color.withValues(alpha: 0.12)
                          : theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? r.color
                            : theme.colorScheme.outline.withValues(alpha: 0.15),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          r.icon,
                          size: 24,
                          color: isSelected
                              ? r.color
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isSelected
                                ? r.color
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            /// ── Filters ───────────────────────────────────────────────────
            Text(
              s.filters,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            _FilterTile(
              icon: Icons.date_range_rounded,
              label: s.dateRange,
              value: _dateRange != null
                  ? '${_formattedDate(_dateRange!.start)}  →  ${_formattedDate(_dateRange!.end)}'
                  : s.selectDateRange,
              isSet: _dateRange != null,
              activeColor: activeColor,
              onTap: _pickDateRange,
              onClear: _dateRange != null
                  ? () => setState(() => _dateRange = null)
                  : null,
            ),

            if (_needsConsumerFilter) ...[
              const SizedBox(height: 10),
              _FilterTile(
                icon: Icons.person_search_rounded,
                label: s.consumer,
                value: _selectedConsumerName ?? s.allConsumers,
                isSet: _selectedConsumerId != null,
                activeColor: activeColor,
                onTap: _pickConsumer,
                onClear: _selectedConsumerId != null
                    ? () => setState(() {
                        _selectedConsumerId = null;
                        _selectedConsumerName = null;
                      })
                    : null,
              ),
            ],

            const SizedBox(height: 24),

            /// ── Report Preview ────────────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: activeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_activeIcon(), color: activeColor, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _reportLabel(
                          _reportTypes
                              .firstWhere((r) => r.type == _selectedType)
                              .labelKey,
                          s,
                        ),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _dateRange != null
                            ? '${_formattedDate(_dateRange!.start)} – ${_formattedDate(_dateRange!.end)}'
                            : s.noDateSelected,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: activeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Preview',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: activeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// Preview card — animates when report type OR consumer changes
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey('$_selectedType-$_selectedConsumerId'),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: activeColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPreview(),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Showing sample data · Generate to get actual results',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            /// ── Action Buttons ────────────────────────────────────────────
            if (_isLoading)
              Center(child: CircularProgressIndicator(color: activeColor))
            else ...[
              AppButton(
                label: s.downloadPdf,
                icon: const Icon(Icons.picture_as_pdf_rounded, size: 20),
                color: activeColor,
                onPressed: () => _generateReport(isPrint: false),
              ),
              const SizedBox(height: 12),
              AppButton.outlined(
                label: s.printReport,
                icon: const Icon(Icons.print_rounded, size: 20),
                color: activeColor,
                onPressed: () => _generateReport(isPrint: true),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Filter Tile ───────────────────────────────────────────────────────────────

class _FilterTile extends StatelessWidget {
  const _FilterTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.isSet,
    required this.activeColor,
    required this.onTap,
    this.onClear,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isSet;
  final Color activeColor;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isSet
              ? activeColor.withValues(alpha: 0.06)
              : theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSet
                ? activeColor.withValues(alpha: 0.4)
                : theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSet ? activeColor : theme.colorScheme.onSurfaceVariant,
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
                      color: isSet
                          ? activeColor
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: isSet ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}

// ── Consumer Picker Sheet ─────────────────────────────────────────────────────
// Now backed by real households via householdListProvider — the same
// provider ConsumersPage/ViewHouseholdsPage use.
//
// CAVEAT: householdListProvider is shared app-wide. Calling `.refresh()`
// here mutates its state, so opening this picker can reset any filter or
// pagination those other pages had set. If that's a problem in practice,
// this should use a dedicated lightweight search provider instead of
// piggy-backing on the shared list.

class _ConsumerPickerSheet extends ConsumerStatefulWidget {
  const _ConsumerPickerSheet();

  @override
  ConsumerState<_ConsumerPickerSheet> createState() =>
      _ConsumerPickerSheetState();
}

class _ConsumerPickerSheetState extends ConsumerState<_ConsumerPickerSheet> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(householdListProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    ref
        .read(householdListProvider.notifier)
        .refresh(search: value.trim().isEmpty ? null : value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(householdListProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (_, scrollController) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Select Consumer',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search by name or ID…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: theme.colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: state.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Failed to load households: $error'),
                  ),
                ),
                data: (data) => ListView(
                  controller: scrollController,
                  children: [
                    ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.people_rounded,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      title: const Text('All Consumers'),
                      subtitle: const Text('Show report for all'),
                      // Empty id = sentinel for "All Consumers", distinct
                      // from a plain dismiss (which pops with null).
                      onTap: () =>
                          Navigator.pop(context, {'id': '', 'name': ''}),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    if (data.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No consumers found',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      ...data.items.map(
                        (HouseholdItem item) => ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.person_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                          title: Text(item.consumerName),
                          subtitle: Text(item.consumerId),
                          // `item.id` is the real household GUID — this is
                          // what gets passed as `houseHoldId` to the report
                          // APIs (ConsumerStatement / DueReports / etc.).
                          onTap: () => Navigator.pop(context, {
                            'id': item.id,
                            'name': item.consumerName,
                          }),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
