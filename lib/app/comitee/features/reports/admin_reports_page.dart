import 'package:dropdown_button2/dropdown_button2.dart';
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

  /// Which export is in flight, so only that button spins. A single bool
  /// could not tell them apart, which is why both used to be swapped out for
  /// one indicator floating in the middle of the page.
  _Export? _running;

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

    setState(() => _running = isPrint ? _Export.print : _Export.pdf);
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
          // Android 11+ cannot write to public Download/ without MediaStore,
          // so this is the normal path on a modern phone rather than a rare
          // failure. The share sheet lets the user put the report wherever
          // they want it, Files/Downloads included.
          if (!mounted) return;
          _showSnack('Choose where to save the report.');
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
      if (mounted) setState(() => _running = null);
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
    final isDrilledIntoDetails =
        _selectedType == ReportType.meterReadings &&
        _selectedConsumerId != null;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Column(
        children: [
          // Pinned above the scroll view. These used to sit under the preview,
          // so on a long report you scrolled past every row to reach them. The
          // shell owns the bottom of the screen — nav bar and docked FAB — so
          // the top is where a page-level toolbar can go.
          _ExportBar(
            theme: theme,
            accent: activeColor,
            pdfLabel: s.downloadPdf,
            printLabel: s.printReport,
            running: _running,
            note: _isExportable ? null : 'This report shows sample data',
            onPdf: () => _generateReport(isPrint: false),
            onPrint: () => _generateReport(isPrint: true),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Export bar ───────────────────────────────────────────────────────────────

/// Which export is running. Null means neither.
enum _Export { pdf, print }

/// The two export actions, pinned above the report so they are reachable
/// without scrolling to the end of a long preview.
///
/// Both buttons stay tappable even when the selected report cannot be
/// exported. Disabling them hid the reason: the explanation lives in
/// `_generateReport`, and a dead button can never reach it, so the user got
/// no response at all. Now the tap lands and says why.
class _ExportBar extends StatelessWidget {
  const _ExportBar({
    required this.theme,
    required this.accent,
    required this.pdfLabel,
    required this.printLabel,
    required this.running,
    required this.onPdf,
    required this.onPrint,
    this.note,
  });

  final ThemeData theme;
  final Color accent;
  final String pdfLabel;
  final String printLabel;
  final _Export? running;
  final String? note;
  final VoidCallback onPdf;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    final busy = running != null;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: pdfLabel,
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                  color: accent,
                  // AppButton already swaps its own label for a spinner and
                  // ignores taps while loading, so the button keeps its place
                  // in the layout instead of disappearing.
                  isLoading: running == _Export.pdf,
                  onPressed: busy ? null : onPdf,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton.outlined(
                  label: printLabel,
                  icon: const Icon(Icons.print_rounded, size: 18),
                  color: accent,
                  isLoading: running == _Export.print,
                  onPressed: busy ? null : onPrint,
                ),
              ),
            ],
          ),
          if (note != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    note!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Consumer Filter Dropdown ─────────────────────────────────────────────────

/// Searchable dropdown for picking a household.
///
/// Built on `DropdownButtonFormField2` so it opens the same rounded menu as
/// [AppDropdown] elsewhere in the app, rather than Material's flat
/// full-width sheet. Filtering is not optional furniture here — households
/// run into the thousands, so the menu carries a search bar and matches on
/// consumer name.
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

  final _searchCtrl = TextEditingController();

  /// The package drives selection through a [ValueListenable]; the parent
  /// still owns the choice, so this only mirrors it.
  late final ValueNotifier<String?> _selected = ValueNotifier<String?>(
    widget.selectedId ?? _allConsumersValue,
  );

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
  void didUpdateWidget(covariant _ConsumerFilterDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedId != oldWidget.selectedId) {
      _selected.value = widget.selectedId ?? _allConsumersValue;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(householdListProvider);
    final isSet = widget.selectedId != null;
    final accent = widget.activeColor;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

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
          loading: () => LinearProgressIndicator(minHeight: 2, color: accent),
          error: (error, _) => Text(
            'Failed to load consumers: $error',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          data: (data) {
            // Search matches on what the row shows, not on the id the item
            // carries — the package's default match function compares
            // values, which here are opaque household uuids.
            final labels = <String, String>{
              _allConsumersValue: widget.allConsumersLabel,
              for (final item in data.items) item.id: item.consumerName,
            };

            return DropdownButtonFormField2<String>(
              valueListenable: _selected,
              isExpanded: true,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isSet ? accent : theme.colorScheme.onSurface,
                fontWeight: isSet ? FontWeight.w600 : FontWeight.normal,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: isSet
                    ? accent.withValues(alpha: 0.06)
                    : theme.colorScheme.surfaceContainerLow,
                // The field draws its own padding through buttonStyleData.
                contentPadding: EdgeInsets.zero,
                border: border(
                  theme.colorScheme.outline.withValues(alpha: 0.15),
                ),
                enabledBorder: border(
                  isSet
                      ? accent.withValues(alpha: 0.4)
                      : theme.colorScheme.outline.withValues(alpha: 0.15),
                ),
                focusedBorder: border(accent, 1.5),
              ),
              buttonStyleData: const FormFieldButtonStyleData(
                height: 52,
                padding: EdgeInsets.only(left: 14, right: 10),
              ),
              iconStyleData: IconStyleData(
                icon: Icon(Icons.expand_more_rounded, color: accent),
                openMenuIcon: Icon(Icons.expand_less_rounded, color: accent),
                iconSize: 24,
              ),
              dropdownStyleData: DropdownStyleData(
                maxHeight: 320,
                padding: const EdgeInsets.symmetric(vertical: 6),
                offset: const Offset(0, -6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withValues(alpha: 0.2)),
                ),
                elevation: 3,
                scrollbarTheme: ScrollbarThemeData(
                  radius: const Radius.circular(20),
                  thickness: WidgetStateProperty.all(4),
                  thumbVisibility: WidgetStateProperty.all(true),
                ),
              ),
              menuItemStyleData: MenuItemStyleData(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                overlayColor: WidgetStateProperty.all(
                  accent.withValues(alpha: 0.08),
                ),
                selectedMenuItemBuilder: (context, child) => Container(
                  color: accent.withValues(alpha: 0.1),
                  child: child,
                ),
              ),
              dropdownSearchData: DropdownSearchData<String>(
                searchController: _searchCtrl,
                searchBarWidgetHeight: 54,
                searchBarWidget: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                  child: TextField(
                    controller: _searchCtrl,
                    style: theme.textTheme.bodyMedium,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Search consumer…',
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                noResultsWidget: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  child: Text(
                    'No consumers match that search',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                searchMatchFn: (item, searchValue) {
                  final query = searchValue.trim().toLowerCase();
                  if (query.isEmpty) return true;
                  final label = labels[item.value] ?? '';
                  return label.toLowerCase().contains(query);
                },
              ),
              // A search term left behind would silently filter the list the
              // next time the menu opens.
              onMenuStateChange: (isOpen) {
                if (!isOpen) _searchCtrl.clear();
              },
              items: [
                DropdownItem<String>(
                  value: _allConsumersValue,
                  height: 48,
                  child: _ConsumerMenuRow(
                    icon: Icons.people_rounded,
                    label: widget.allConsumersLabel,
                  ),
                ),
                ...data.items.map(
                  (HouseholdItem item) => DropdownItem<String>(
                    value: item.id,
                    height: 48,
                    child: _ConsumerMenuRow(
                      icon: Icons.person_rounded,
                      label: item.consumerName,
                    ),
                  ),
                ),
              ],
              onChanged: (value) {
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

/// One row of the consumer menu — icon plus name, ellipsised.
class _ConsumerMenuRow extends StatelessWidget {
  const _ConsumerMenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
