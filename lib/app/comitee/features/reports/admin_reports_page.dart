import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/bill_collection_report.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/consumer_report.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/meter_reading_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/annual_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/expense_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/income_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/report_type_selector.dart';
// Real household data for the consumer picker.
import 'package:water_bill_manager/app/employee/data/model/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/presentation/notifiers/house_hold_list_provider.dart';

class AdminReportScreen extends ConsumerStatefulWidget {
  const AdminReportScreen({super.key});

  @override
  ConsumerState<AdminReportScreen> createState() => _AdminReportScreenState();
}

class _AdminReportScreenState extends ConsumerState<AdminReportScreen> {
  ReportType _selectedType = ReportType.billCollection;

  String? _selectedConsumerId;
  String? _selectedConsumerName;

  bool _isLoading = false;

  // ── Report type config ────────────────────────────────────────────────────
  // NOTE: labels 'Due Report' and 'Consumer Statement' / 'Due Details' are
  // hardcoded (no AppStrings entries exist for them yet) — add getters to
  // AppStrings and swap these back to `s.xxx` if you want them localized.

  List<ReportTypeConfig> _reportTypes(AppStrings s) => [
    const ReportTypeConfig(
      type: ReportType.billCollection,
      label: 'Due Report',
      icon: Icons.receipt_long_rounded,
      color: Colors.teal,
    ),
    ReportTypeConfig(
      type: ReportType.income,
      label: s.incomeReport,
      icon: Icons.trending_up_rounded,
      color: const Color(0xFF2E7D32),
    ),
    ReportTypeConfig(
      type: ReportType.expense,
      label: s.expenseReport,
      icon: Icons.trending_down_rounded,
      color: const Color(0xFFC62828),
    ),
    ReportTypeConfig(
      type: ReportType.annualSummary,
      label: s.annualSummaryReport,
      icon: Icons.bar_chart_rounded,
      color: Colors.indigo,
    ),
    const ReportTypeConfig(
      type: ReportType.consumer,
      label: 'Consumer Statement',
      icon: Icons.people_rounded,
      color: Colors.purple,
    ),
    const ReportTypeConfig(
      type: ReportType.meterReadings,
      label: 'Due Details',
      icon: Icons.fact_check_rounded,
      color: Colors.blueGrey,
    ),
  ];

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Returns to the Due Report list, clearing whichever consumer was
  /// drilled into so it reopens on "All Consumers".
  void _backToDueReport() {
    setState(() {
      _selectedType = ReportType.billCollection;
      _selectedConsumerId = null;
      _selectedConsumerName = null;
    });
  }

  /// Called from BillCollectionReportPreview's "View" action — jumps to
  /// the Due Details report for that consumer.
  void _openDueDetails(String houseHoldId, String consumerName) {
    setState(() {
      _selectedType = ReportType.meterReadings;
      _selectedConsumerId = houseHoldId;
      _selectedConsumerName = consumerName;
    });
  }

  /// Returns the correct preview widget for the selected report type
  Widget _buildPreview() {
    return switch (_selectedType) {
      ReportType.billCollection => BillCollectionReportPreview(
        houseHoldId: _selectedConsumerId,
        onViewDetails: _openDueDetails,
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
    final reportTypes = _reportTypes(s);
    final activeConfig = reportTypeConfigFor(reportTypes, _selectedType);
    final activeColor = activeConfig.color;
    final isDrilledIntoDetails =
        _selectedType == ReportType.meterReadings &&
        _selectedConsumerId != null;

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
            const SizedBox(height: 8),
            ReportTypeSelector(
              types: reportTypes,
              selected: _selectedType,
              onChanged: (value) {
                setState(() {
                  _selectedType = value;
                  _selectedConsumerId = null;
                  _selectedConsumerName = null;
                });
              },
            ),

            if (isDrilledIntoDetails) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _backToDueReport,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: const Text('Back to Due Report'),
              ),
            ],

            const SizedBox(height: 20),

            /// ── Filters ───────────────────────────────────────────────────
            if (reportTypeNeedsConsumerFilter(_selectedType)) ...[
              Text(
                s.filters,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 24),
            ],

            /// ── Report Preview ────────────────────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: activeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(activeConfig.icon, color: activeColor, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    activeConfig.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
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
                    children: [_buildPreview()],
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
