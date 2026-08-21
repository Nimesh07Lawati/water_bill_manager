// lib/app/comitee/features/payment/presentation/water_payment_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/services/snackbar_services.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_repo.dart';

class WaterPaymentPage extends ConsumerStatefulWidget {
  const WaterPaymentPage({super.key});

  @override
  ConsumerState<WaterPaymentPage> createState() => _WaterPaymentPageState();
}

class _WaterPaymentPageState extends ConsumerState<WaterPaymentPage> {
  // Tracks which payment's print is in flight, so only that tile shows a
  // spinner instead of blocking the whole screen.
  String? _printingPaymentId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(waterPaymentNotifierProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(waterPaymentNotifierProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Water Payments',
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
              ref.read(waterPaymentNotifierProvider.notifier).refresh(),
        ),
        data: (page) => RefreshIndicator(
          onRefresh: () =>
              ref.read(waterPaymentNotifierProvider.notifier).refresh(),
          child: page.items.isEmpty
              ? const _EmptyView()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: page.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final payment = page.items[index];
                    return _PaymentTile(
                      payment: payment,
                      isPrinting: _printingPaymentId == payment.id,
                      onPrint: () => _handlePrint(context, payment),
                    );
                  },
                ),
        ),
      ),
    );
  }

  String _errorMessage(Object err) {
    if (err is Failure) return err.message;
    return 'Something went wrong. Please try again.';
  }

  Future<void> _handlePrint(
    BuildContext context,
    WaterPaymentModel payment,
  ) async {
    setState(() => _printingPaymentId = payment.id);

    final repo = ref.read(waterReceiptRepositoryProvider);
    final result = await repo.addWaterReceipt(
      AddWaterReceiptRequest(waterPaymentId: payment.id),
    );

    if (!mounted) return;
    setState(() => _printingPaymentId = null);

    await result.match(
      (failure) {
        if (!context.mounted) return;
        SnackbarService.showTop(
          context,
          failure.message,
          icon: Icons.error_outline_rounded,
          backgroundColor: Colors.red.shade600,
        );
      },
      (detail) async {
        try {
          final pdf = pw.Document();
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
                      'Water Payment Receipt',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Divider(),
                  _pdfRow('Consumer Name', detail.consumerName),
                  _pdfRow('Consumer Id', detail.consumerId),
                  _pdfRow('Address', detail.address),
                  _pdfRow('Contact Number', detail.contactNumber),
                  _pdfRow('Bill Number', detail.billNumber),
                  _pdfRow('Bill Date', detail.billDate),
                  _pdfRow('Status', detail.billStatus.label),
                  pw.SizedBox(height: 8),
                  _pdfRow(
                    'Previous Reading',
                    detail.previousReading.toStringAsFixed(0),
                  ),
                  _pdfRow(
                    'Current Reading',
                    detail.currentReading.toStringAsFixed(0),
                  ),
                  _pdfRow(
                    'Consumption',
                    '${detail.consumption.toStringAsFixed(0)} kL',
                  ),
                  pw.Divider(),
                  pw.SizedBox(height: 12),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      'Total Amount: Rs. ${detail.totalAmount.toStringAsFixed(0)}',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      'Amount Paid: Rs. ${detail.paidAmount.toStringAsFixed(0)}',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      'Outstanding: Rs. ${detail.outstandingAmount.toStringAsFixed(0)}',
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          );

          await Printing.layoutPdf(
            onLayout: (_) async => pdf.save(),
            name: 'receipt_${detail.billNumber}.pdf',
          );
        } catch (e) {
          if (!context.mounted) return;
          SnackbarService.showTop(
            context,
            'Could not generate the receipt PDF',
            icon: Icons.error_outline_rounded,
            backgroundColor: Colors.red.shade600,
          );
        }
      },
    );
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

// ── Payment tile ──────────────────────────────────────────────────────────────

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.payment,
    required this.onPrint,
    this.isPrinting = false,
  });

  final WaterPaymentModel payment;
  final VoidCallback onPrint;
  final bool isPrinting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.payments_rounded,
                  color: Colors.green,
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
                child: isPrinting
                    ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : IconButton(
                        onPressed: onPrint,
                        icon: const Icon(Icons.print_outlined),
                        iconSize: 20,
                        padding: EdgeInsets.zero,
                        color: theme.colorScheme.primary,
                        tooltip: 'Print receipt',
                      ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // ── Payment date — moved below the header ──────────────────────
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              payment.paymentDate,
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
              _row(theme, 'Consumer Name', payment.consumerName),
              _row(theme, 'Payment Number', payment.paymentNumber),
              _row(
                theme,
                'Amount Paid',
                'Rs. ${payment.paidAmount.toStringAsFixed(0)}',
                valueColor: Colors.green.shade700,
                bold: true,
                isLast: true,
              ),
            ],
          ),
        ],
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
                  Icons.payments_outlined,
                  size: 40,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No payments found',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Payments will appear here once recorded',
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
