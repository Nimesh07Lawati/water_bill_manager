// lib/app/comitee/features/bill/presentation/water_billing_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/services/snackbar_services.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_repo.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/water_billing_notifier.dart';

import '../../../../app_core/constants/enums/bill_status.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/pdf_fonts.dart';

class WaterBillingPage extends ConsumerWidget {
  const WaterBillingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(waterBillingNotifierProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Water Billing',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => _ErrorView(
          message: _errorMessage(err),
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
                    onPrint: () => _handlePrint(context, page.items[index]),
                  ),
                ),
        ),
      ),
    );
  }

  String _errorMessage(Object err) {
    if (err is Failure) return err.message;
    return 'Something went wrong. Please try again.';
  }

  static Future<void> _handlePrint(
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
                  'Jalakanya Khaneypani',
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

class _BillTile extends ConsumerWidget {
  const _BillTile({required this.bill, required this.onPrint});
  final WaterBillingModel bill;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final status = bill.billStatus;

    // The tariff from the API is the real figure. The rate derived from
    // this bill stands in while that request is in flight, and if it
    // fails outright — so the row holds its place instead of popping in
    // and out as the list loads.
    final rate =
        ref.watch(householdRateProvider(bill.houseHoldId)).value ??
        bill.effectiveRatePerUnit;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          // ── Header: logo | centered title | print icon ─────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.water_drop_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Jalakanya Khaneypani',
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
                  onPressed: onPrint,
                  icon: const Icon(Icons.print_outlined),
                  iconSize: 20,
                  padding: EdgeInsets.zero,
                  color: theme.colorScheme.primary,
                  tooltip: 'Print bill',
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // ── Bill date — moved below the header ─────────────────────────
          Align(
            alignment: Alignment.center,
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

          // ── Fields — table format ────────────────────────────────────
          Table(
            columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1)},
            children: [
              _row(theme, 'Consumer Name', bill.consumerName),
              _row(theme, 'Bill Number', bill.billNumber),
              _statusRow(theme, status),
              _row(
                theme,
                'Previous Reading',
                bill.previousReading.toStringAsFixed(0),
              ),
              _row(
                theme,
                'Current Reading',
                bill.currentReading.toStringAsFixed(0),
              ),
              _row(
                theme,
                'Consumption',
                '${bill.consumption.toStringAsFixed(0)} kL',
              ),
              if (rate != null)
                _row(theme, 'Rate / kL', 'Rs. ${_formatRate(rate)}'),
              _row(
                theme,
                'Total Amount',
                'Rs. ${bill.totalAmount.toStringAsFixed(0)}',
              ),
              _row(
                theme,
                'Amount Due',
                'Rs. ${bill.outstandingAmount.toStringAsFixed(0)}',
                valueColor: bill.outstandingAmount > 0
                    ? status.color
                    : Colors.green,
                bold: true,
                isLast: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Rates rarely land on whole rupees — Rs. 300 over 8 kL is 37.5 — so
  /// keep two decimals unless the value is exact, rather than rounding
  /// away the part that explains the total.
  static String _formatRate(double rate) {
    return rate == rate.roundToDouble()
        ? rate.toStringAsFixed(0)
        : rate.toStringAsFixed(2);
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

  TableRow _statusRow(ThemeData theme, BillStatus status) {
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
            'Status',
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
                    status.label,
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

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                'No bills found',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bills will appear here once generated',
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

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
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
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
