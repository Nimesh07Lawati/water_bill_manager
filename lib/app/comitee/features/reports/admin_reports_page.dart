import 'package:water_bill_manager/app/app_core/widgets/page_heading.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/services/pdf_download_service.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/bill_collection_report.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/consumer_report.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/meter_reading_report.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/presentation/report_provider.dart';
import 'package:water_bill_manager/app/comitee/features/reports/report_pdf.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/annual_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/expense_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/income_report.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/report_widgets/report_type_selector.dart';
// Real household data for the consumer picker.
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';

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

  static const _downloads = PdfDownloadService();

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

  void _onConsumerSelected(String? id, String? name) {
    setState(() {
      _selectedConsumerId = id;
      _selectedConsumerName = name;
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

  /// True when the selected report has a real data source behind it.
  ///
  /// Income, Expense and Annual Summary are still hardcoded sample rows
  /// in their preview widgets — invented names and figures. Exporting
  /// those would hand a committee a printed financial statement made of
  /// fabricated numbers, so the buttons refuse rather than produce one.
  /// Wire those previews to waterIncomeNotifierProvider /
  /// waterExpenseNotifierProvider and this gate can go.
  bool get _isExportable => switch (_selectedType) {
    ReportType.billCollection ||
    ReportType.consumer ||
    ReportType.meterReadings => true,
    ReportType.income ||
    ReportType.expense ||
    ReportType.annualSummary => false,
  };

  /// Both report types keyed by a consumer need one picked first — the
  /// provider family takes a non-null id.
  bool get _needsConsumer =>
      (_selectedType == ReportType.consumer ||
          _selectedType == ReportType.meterReadings) &&
      _selectedConsumerId == null;

  /// Builds the document for the current selection from the same
  /// providers the preview is showing. Those are already resolved by the
  /// time a button can be pressed, so this reads from cache rather than
  /// firing a fresh request.
  Future<(pw.Document, String)> _buildDocument() async {
    switch (_selectedType) {
      case ReportType.billCollection:
        final report = await ref.read(
          dueReportsProvider(_selectedConsumerId).future,
        );
        return (
          buildDueReportPdf(report, consumerName: _selectedConsumerName),
          'due-report',
        );

      case ReportType.consumer:
        final statement = await ref.read(
          consumerStatementProvider(_selectedConsumerId!).future,
        );
        return (
          buildConsumerStatementPdf(statement),
          'consumer-statement-${statement.consumerId}',
        );

      case ReportType.meterReadings:
        final details = await ref.read(
          dueDetailsReportProvider(_selectedConsumerId!).future,
        );
        return (
          buildDueDetailsPdf(details),
          'due-details-${details.consumerId}',
        );

      case ReportType.income:
      case ReportType.expense:
      case ReportType.annualSummary:
        throw StateError('This report has no data source yet.');
    }
  }

  Future<void> _generateReport({required bool isPrint}) async {
    if (!_isExportable) {
      _showSnack(
        'This report still shows sample data, so there is nothing real to '
        'export yet.',
      );
      return;
    }
    if (_needsConsumer) {
      _showSnack('Pick a consumer first.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final (doc, name) = await _buildDocument();
      final bytes = await doc.save();
      if (!mounted) return;

      final filename = '$name.pdf';
      if (isPrint) {
        await Printing.layoutPdf(onLayout: (_) async => bytes, name: filename);
      } else {
        // Write the file to the device rather than opening the share sheet:
        // committees want the PDF sitting in Downloads to attach or print
        // later, not a one-shot hand-off to another app.
        try {
          final saved = await _downloads.save(bytes, filename);
          if (!mounted) return;
          _showSnack('Saved to ${saved.locationLabel} — ${saved.fileName}');
        } on PdfSaveException {
          // Nothing writable is left, so fall back to the share sheet so the
          // user still gets the report out of the app somehow.
          if (!mounted) return;
          await Printing.sharePdf(bytes: bytes, filename: filename);
        }
      }
    } catch (e) {
      if (!mounted) return;
      _showSnack(
        'Could not build the report. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    SnackbarService.showTop(
      context,
      msg,
      icon: isError ? Icons.error_outline_rounded : Icons.info_outline_rounded,
      backgroundColor: isError ? Colors.red.shade600 : null,
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final reportTypes = _reportTypes(s);
    final activeConfig = reportTypeConfigFor(reportTypes, _selectedType);
    final activeColor = activeConfig.color;
    final canExport = _isExportable && !_needsConsumer;
    final isDrilledIntoDetails =
        _selectedType == ReportType.meterReadings &&
        _selectedConsumerId != null;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeading(s.reports),
          Expanded(
            child: SingleChildScrollView(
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
                    _ConsumerFilterDropdown(
                      label: s.consumer,
                      activeColor: activeColor,
                      selectedId: _selectedConsumerId,
                      selectedName: _selectedConsumerName,
                      allConsumersLabel: s.allConsumers,
                      onSelected: _onConsumerSelected,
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
                        child: Icon(
                          activeConfig.icon,
                          color: activeColor,
                          size: 18,
                        ),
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
                      onPressed: canExport
                          ? () => _generateReport(isPrint: false)
                          : null,
                    ),
                    const SizedBox(height: 12),
                    AppButton.outlined(
                      label: s.printReport,
                      icon: const Icon(Icons.print_rounded, size: 20),
                      color: activeColor,
                      onPressed: canExport
                          ? () => _generateReport(isPrint: true)
                          : null,
                    ),
                    if (!_isExportable) ...[
                      const SizedBox(height: 8),
                      Text(
                        'This is Sample Data',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Consumer Filter Dropdown ─────────────────────────────────────────────────

/// Searchable dropdown for picking a household — replaces the old
/// bottom-sheet picker with a `DropdownMenu`, which behaves like the
/// [ReportTypeSelector] dropdown but lets you type to filter the list
/// (households can run into the thousands, so a plain dropdown without
/// filtering wouldn't be usable).
class _ConsumerFilterDropdown extends ConsumerStatefulWidget {
  const _ConsumerFilterDropdown({
    required this.label,
    required this.activeColor,
    required this.selectedId,
    required this.selectedName,
    required this.allConsumersLabel,
    required this.onSelected,
  });

  final String label;
  final Color activeColor;
  final String? selectedId;
  final String? selectedName;
  final String allConsumersLabel;
  final void Function(String? id, String? name) onSelected;

  @override
  ConsumerState<_ConsumerFilterDropdown> createState() =>
      _ConsumerFilterDropdownState();
}

class _ConsumerFilterDropdownState
    extends ConsumerState<_ConsumerFilterDropdown> {
  static const _allConsumersValue = '';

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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(householdListProvider);
    final isSet = widget.selectedId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        state.when(
          loading: () =>
              LinearProgressIndicator(minHeight: 2, color: widget.activeColor),
          error: (error, _) => Text(
            'Failed to load consumers: $error',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          data: (data) {
            final entries = <DropdownMenuEntry<String>>[
              DropdownMenuEntry(
                value: _allConsumersValue,
                label: widget.allConsumersLabel,
                leadingIcon: const Icon(Icons.people_rounded, size: 18),
              ),
              ...data.items.map(
                (HouseholdItem item) => DropdownMenuEntry<String>(
                  value: item.id,
                  label: item.consumerName,
                  leadingIcon: const Icon(Icons.person_rounded, size: 18),
                ),
              ),
            ];

            return DropdownMenu<String>(
              key: ValueKey('consumer-dropdown-${data.items.length}'),
              width: MediaQuery.sizeOf(context).width - 32,
              initialSelection: widget.selectedId ?? _allConsumersValue,
              enableFilter: true,
              enableSearch: true,
              requestFocusOnTap: true,
              trailingIcon: Icon(
                Icons.expand_more_rounded,
                color: widget.activeColor,
              ),
              selectedTrailingIcon: Icon(
                Icons.expand_less_rounded,
                color: widget.activeColor,
              ),
              textStyle: theme.textTheme.bodyMedium?.copyWith(
                color: isSet ? widget.activeColor : null,
                fontWeight: isSet ? FontWeight.w600 : FontWeight.normal,
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: isSet
                    ? widget.activeColor.withValues(alpha: 0.06)
                    : theme.colorScheme.surfaceContainerLow,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.15),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isSet
                        ? widget.activeColor.withValues(alpha: 0.4)
                        : theme.colorScheme.outline.withValues(alpha: 0.15),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: widget.activeColor, width: 1.5),
                ),
              ),
              dropdownMenuEntries: entries,
              onSelected: (value) {
                if (value == null || value == _allConsumersValue) {
                  widget.onSelected(null, null);
                  return;
                }
                final match = data.items
                    .where((item) => item.id == value)
                    .toList();
                widget.onSelected(
                  value,
                  match.isEmpty ? null : match.first.consumerName,
                );
              },
            );
          },
        ),
      ],
    );
  }
}
