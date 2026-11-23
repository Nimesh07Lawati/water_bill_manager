// lib/app/comitee/features/payment/presentation/water_payment_page.dart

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
import 'package:water_bill_manager/app/app_core/widgets/page_heading.dart';
import 'package:water_bill_manager/app/app_core/widgets/print_options_sheet.dart';
import 'package:water_bill_manager/app/app_core/widgets/receipt_preview.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/payment_receipt.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_notifier.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/pdf_fonts.dart';

class WaterPaymentPage extends ConsumerStatefulWidget {
  const WaterPaymentPage({super.key});

  @override
  ConsumerState<WaterPaymentPage> createState() => _WaterPaymentPageState();
}

class _WaterPaymentPageState extends ConsumerState<WaterPaymentPage> {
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
    final s = ref.watch(stringsProvider);
    final state = ref.watch(waterPaymentNotifierProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Column(
        children: [
          PageHeading(s.waterPayments),
          Expanded(
            child: state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => _ErrorView(
                message: _errorMessage(err, s),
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
                            onPrint: () => _handlePrint(context, payment),
                          );
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _errorMessage(Object err, AppStrings s) {
    // A Failure carries a server message, which arrives in whatever language
    // the API speaks — only the local fallback can be translated here.
    if (err is Failure) return err.message;
    return s.somethingWentWrong;
  }

  /// Asks where the receipt should go, then sends it.
  ///
  /// Both paths build from the payment already on screen. This used to POST
  /// AddWaterReceipt first and print from its response, because the receipt
  /// carried fields the payment list does not have (address, bill number,
  /// meter readings, outstanding). That made the print button a *write*:
  /// every tap tried to create a receipt row, so a second tap on the same
  /// payment hit a duplicate and the server answered 500 — the dialog never
  /// opened at all.
  ///
  /// Printing is now a pure local render of the fields FilterWaterPayment
  /// returns, matching how the billing page has always worked. It cannot fail
  /// on the server, and it re-prints as often as you like. The trade-off is a
  /// leaner receipt: the fields that only existed on the receipt record are
  /// gone until there's a GET endpoint to read them from.
  ///
  /// The two destinations are not interchangeable — see `_handlePrint` in
  /// water_billing_page for why the committee's 58 mm Bluetooth printer
  /// cannot be reached through a PDF.
  Future<void> _handlePrint(
    BuildContext context,
    WaterPaymentModel payment,
  ) async {
    final target = await showPrintOptionsSheet(context);
    if (target == null || !context.mounted) return;

    switch (target) {
      case PrintTarget.pdf:
        await _printPdf(context, payment);

      case PrintTarget.thermal:
        await _printThermal(
          context,
          payment,
          ref.read(savedPrinterProvider).value,
        );

      case PrintTarget.preview:
        // Renders the same raster the printer is sent, so the slip can be
        // checked — layout, Devanagari, the lot — with no printer present.
        await showReceiptPreview(
          context,
          buildPaymentReceiptRows(payment),
          title: 'Receipt preview',
        );

      case PrintTarget.choosePrinter:
        // The picker saves the choice itself, so the next print skips
        // straight to PrintTarget.thermal.
        final chosen = await showPrinterPickerSheet(context);
        if (chosen == null || !context.mounted) return;
        await _printThermal(context, payment, chosen);
    }
  }

  Future<void> _printThermal(
    BuildContext context,
    WaterPaymentModel payment,
    ThermalPrinter? printer,
  ) async {
    if (printer == null) return;

    // Rasterising and pushing the receipt over Bluetooth takes a couple of
    // seconds, and the printer gives no feedback until paper moves — so say
    // something immediately rather than leaving the tap looking dead.
    SnackbarService.showTop(
      context,
      'Sending to ${printer.name}…',
      icon: Icons.print_rounded,
    );

    try {
      final bytes = await buildPaymentReceiptBytes(payment);
      await ref
          .read(thermalPrinterServiceProvider)
          .printReceipt(bytes, printer);

      if (!context.mounted) return;
      SnackbarService.showTop(
        context,
        'Receipt sent to ${printer.name}',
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
        'Could not print the receipt',
        icon: Icons.error_outline_rounded,
        backgroundColor: Colors.red.shade600,
      );
    }
  }

  Future<void> _printPdf(
    BuildContext context,
    WaterPaymentModel payment,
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
                  'Water Payment Receipt',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              _pdfRow('Consumer Name', payment.consumerName),
              _pdfRow('Payment Number', payment.paymentNumber),
              _pdfRow('Payment Date', payment.paymentDateBs),
              pw.Divider(),
              pw.SizedBox(height: 12),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Amount Paid: Rs. ${payment.paidAmount.toStringAsFixed(0)}',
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
        name: 'receipt_${payment.paymentNumber}.pdf',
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

class _PaymentTile extends ConsumerWidget {
  const _PaymentTile({required this.payment, required this.onPrint});

  final WaterPaymentModel payment;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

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
              // Same brand coin the bill tile carries: both slips are
              // letterheaded by the committee, not colour-coded by type.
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
                  onPressed: onPrint,
                  icon: const Icon(Icons.print_outlined),
                  iconSize: 20,
                  padding: EdgeInsets.zero,
                  color: theme.colorScheme.primary,
                  tooltip: s.printReceipt,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // ── Payment date — moved below the header ──────────────────────
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              payment.paymentDateBs,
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
              _row(theme, s.consumerName, payment.consumerName),
              _row(theme, s.paymentNumber, payment.paymentNumber),
              _row(
                theme,
                s.amountPaid,
                s.formatAmount(payment.paidAmount),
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
                  Icons.payments_outlined,
                  size: 40,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.noPaymentsFound,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.paymentsAppearOnceRecorded,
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
