// lib/app/comitee/features/bill/presentation/water_billing_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:water_bill_manager/app/app_core/constants/organisation.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_strings.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/providers/thermal_printer_providers.dart';
import 'package:water_bill_manager/app/app_core/services/snackbar_services.dart';
import 'package:water_bill_manager/app/app_core/services/thermal_printer_service.dart';
import 'package:water_bill_manager/app/app_core/widgets/elite_space_logo.dart';
import 'package:water_bill_manager/app/app_core/widgets/print_options_sheet.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_repo.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/bill_receipt.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/water_billing_notifier.dart';

import '../../../../app_core/constants/enums/bill_status.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/pdf_fonts.dart';

class WaterBillingPage extends ConsumerWidget {
  const WaterBillingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final state = ref.watch(waterBillingNotifierProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _ErrorView(
          message: _errorMessage(err, s),
          onRetry: () =>
              ref.read(waterBillingNotifierProvider.notifier).refresh(),
        ),
        data: (page) => RefreshIndicator(
          onRefresh: () =>
              ref.read(waterBillingNotifierProvider.notifier).refresh(),
          child: page.items.isEmpty
              ? const _EmptyView()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: page.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _BillTile(
                    bill: page.items[index],
                    onPrint: (rate) =>
                        _handlePrint(context, ref, page.items[index], rate),
                  ),
                ),
        ),
      ),
    );
  }

  String _errorMessage(Object err, AppStrings s) {
    // A Failure carries a server message, which arrives in whatever language
    // the API speaks — only the local fallback can be translated here.
    if (err is Failure) return err.message;
    return s.somethingWentWrong;
  }

  /// Asks where the bill should go, then sends it.
  ///
  /// The two paths are not interchangeable. A PDF goes to the Android print
  /// framework, which only reaches printers with a system print service
  /// (Mopria, IPP, a vendor plugin) — handy for an office printer, useless for
  /// the committee's 58 mm Bluetooth unit, which is a raw ESC/POS byte sink
  /// and never shows up in that dialog. [_printThermal] talks to it directly.
  static Future<void> _handlePrint(
    BuildContext context,
    WidgetRef ref,
    WaterBillingModel bill,
    double? ratePerUnit,
  ) async {
    final target = await showPrintOptionsSheet(context);
    if (target == null || !context.mounted) return;

    switch (target) {
      case PrintTarget.pdf:
        await _printPdf(context, bill);

      case PrintTarget.thermal:
        await _printThermal(
          context,
          ref,
          bill,
          ratePerUnit,
          ref.read(savedPrinterProvider).value,
        );

      case PrintTarget.choosePrinter:
        // The picker saves the choice itself, so the next print skips
        // straight to PrintTarget.thermal.
        final chosen = await showPrinterPickerSheet(context);
        if (chosen == null || !context.mounted) return;
        await _printThermal(context, ref, bill, ratePerUnit, chosen);
    }
  }

  static Future<void> _printThermal(
    BuildContext context,
    WidgetRef ref,
    WaterBillingModel bill,
    double? ratePerUnit,
    ThermalPrinter? printer,
  ) async {
    if (printer == null) return;

    // Rasterising and pushing ~30 KB over Bluetooth takes a couple of
    // seconds, and the printer gives no feedback until paper moves — so say
    // something immediately rather than leaving the tap looking dead.
    SnackbarService.showTop(
      context,
      'Sending to ${printer.name}…',
      icon: Icons.print_rounded,
    );

    try {
      final bytes = await buildBillReceiptBytes(bill, ratePerUnit: ratePerUnit);
      await ref
          .read(thermalPrinterServiceProvider)
          .printReceipt(bytes, printer);

      if (!context.mounted) return;
      SnackbarService.showTop(
        context,
        'Bill sent to ${printer.name}',
        icon: Icons.check_circle_outline_rounded,
        backgroundColor: Colors.green.shade600,
      );
    } on ThermalPrinterException catch (e) {
      if (!context.mounted) return;
      SnackbarService.showTop(
        context,
        e.message,
        icon: Icons.print_disabled_rounded,
        backgroundColor: Colors.red.shade600,
      );
    } catch (_) {
      if (!context.mounted) return;
      SnackbarService.showTop(
        context,
        'Could not print the bill',
        icon: Icons.error_outline_rounded,
        backgroundColor: Colors.red.shade600,
      );
    }
  }

  static Future<void> _printPdf(
    BuildContext context,
    WaterBillingModel bill,
  ) async {
    try {
      await PdfFonts.ensureLoaded();
      final pdf = pw.Document(theme: PdfFonts.theme);
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a5,
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  kOrganisationName,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'Water Bill',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              _pdfRow('Consumer Name', bill.consumerName),
              _pdfRow('Bill Number', bill.billNumber),
              _pdfRow('Bill Date', bill.billDate),
              _pdfRow('Status', bill.billStatus.label),
              _pdfRow(
                'Previous Reading',
                bill.previousReading.toStringAsFixed(0),
              ),
              _pdfRow(
                'Current Reading',
                bill.currentReading.toStringAsFixed(0),
              ),
              _pdfRow(
                'Consumption',
                '${bill.consumption.toStringAsFixed(0)} kL',
              ),
              pw.Divider(),
              pw.SizedBox(height: 12),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Total Amount: Rs. ${bill.totalAmount.toStringAsFixed(0)}',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Amount Due: Rs. ${bill.outstandingAmount.toStringAsFixed(0)}',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      await Printing.layoutPdf(
        onLayout: (_) async => pdf.save(),
        name: 'bill_${bill.billNumber}.pdf',
      );
    } catch (e) {
      if (!context.mounted) return;
      SnackbarService.showTop(
        context,
        'Could not generate the bill PDF',
        icon: Icons.error_outline_rounded,
        backgroundColor: Colors.red.shade600,
      );
    }
  }

  static pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 11)),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// ── Bill tile ─────────────────────────────────────────────────────────────────

/// One bill in the list, letterheaded like the payment slip next door.
///
/// Collapsed it is the same height as a payment card — header, date, three
/// rows — so the two tabs read as one app. Tapping unfolds the readings,
/// rate and totals in place. Those belong to the printed slip rather than
/// to a list, and rendering them in every row is what made three bills fill
/// a screen.
class _BillTile extends ConsumerStatefulWidget {
  const _BillTile({required this.bill, required this.onPrint});
  final WaterBillingModel bill;

  /// Carries the resolved tariff out with the tap: only the tile knows it
  /// (it comes from a per-household provider), and the receipt prints it.
  final ValueChanged<double?> onPrint;

  @override
  ConsumerState<_BillTile> createState() => _BillTileState();
}

class _BillTileState extends ConsumerState<_BillTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bill = widget.bill;
    final status = bill.billStatus;

    // The tariff from the API is the real figure. The rate derived from
    // this bill stands in while that request is in flight, and if it
    // fails outright — so the row holds its place instead of popping in
    // and out as the list loads.
    final rate =
        ref.watch(householdRateProvider(bill.houseHoldId)).value ??
        bill.effectiveRatePerUnit;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      // Keeps the tap ripple and the unfolding rows inside the corners.
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                // ── Header: logo | centered title | print icon ───────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // The brand coin rather than a tinted water drop: this
                    // row is the slip's letterhead, and the mark is what the
                    // consumer already sees on the QR sticker glued to their
                    // meter.
                    const EliteSpaceLogo(size: 36),
                    Expanded(
                      child: Center(
                        child: Text(
                          kOrganisationName,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: IconButton(
                        onPressed: () => widget.onPrint(rate),
                        icon: const Icon(Icons.print_outlined),
                        iconSize: 20,
                        padding: EdgeInsets.zero,
                        color: theme.colorScheme.primary,
                        tooltip: s.printBill,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // ── Bill date — moved below the header ───────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    bill.billDate,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Divider(
                  height: 1,
                  color: theme.colorScheme.outline.withValues(alpha: 0.1),
                ),
                const SizedBox(height: 12),

                // ── Fields — table format ────────────────────────────────
                // Collapsed, this is the payment card's three rows: who,
                // which slip, what is owed. The rest unfolds between them.
                Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: FlexColumnWidth(1),
                  },
                  children: [
                    _row(theme, s.consumerName, bill.consumerName),
                    _row(theme, s.billNumber, bill.billNumber),
                    if (_isExpanded) ...[
                      _statusRow(theme, s, status),
                      _row(
                        theme,
                        s.previousReading,
                        s.formatNumber(bill.previousReading),
                      ),
                      _row(
                        theme,
                        s.currentReading,
                        s.formatNumber(bill.currentReading),
                      ),
                      _row(
                        theme,
                        s.consumption,
                        '${s.formatNumber(bill.consumption)} ${s.unitKiloLitre}',
                      ),
                      if (rate != null)
                        _row(theme, s.ratePerUnit, s.formatAmount(rate)),
                      _row(
                        theme,
                        s.totalAmount,
                        s.formatAmount(bill.totalAmount),
                      ),
                    ],
                    _row(
                      theme,
                      s.amountDue,
                      s.formatAmount(bill.outstandingAmount),
                      valueColor: bill.outstandingAmount > 0
                          ? status.color
                          : Colors.green,
                      bold: true,
                      isLast: true,
                    ),
                  ],
                ),

                // ── Expand affordance ────────────────────────────────────
                // A chevron rather than a labelled button: the card is the
                // control, and the payment card beside it has no such
                // furniture to match.
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TableRow _row(
    ThemeData theme,
    String label,
    String value, {
    Color? valueColor,
    bool bold = false,
    bool isLast = false,
  }) {
    return TableRow(
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.08),
                ),
              ),
            ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }

  TableRow _statusRow(ThemeData theme, AppStrings s, BillStatus status) {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.08),
          ),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(
            s.status,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: status.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(status.icon, size: 12, color: status.color),
                  const SizedBox(width: 4),
                  Text(
                    status.localized(s),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: status.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyView extends ConsumerWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 40,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.noBillsFound,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.billsAppearOnceGenerated,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Error state ───────────────────────────────────────────────────────────────

class _ErrorView extends ConsumerWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Center(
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
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(s.retry)),
          ],
        ),
      ),
    );
  }
}
