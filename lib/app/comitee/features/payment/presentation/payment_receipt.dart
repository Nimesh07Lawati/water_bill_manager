// lib/app/comitee/features/payment/presentation/payment_receipt.dart

import 'package:water_bill_manager/app/app_core/constants/organisation.dart';
import 'package:water_bill_manager/app/app_core/services/escpos_receipt.dart';
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';

/// The payment laid out for 58 mm paper.
///
/// Deliberately thin, for the same reason the PDF is: FilterWaterPayment
/// returns four printable fields, and printing stays a pure local render so a
/// re-print never becomes a write. See `_handlePrint` in water_payment_page
/// for the history behind that.
List<ReceiptRow> buildPaymentReceiptRows(WaterPaymentModel payment) {
  return [
    const ReceiptGap(8),
    const ReceiptText(kOrganisationName, size: 30, bold: true),
    const ReceiptText('Payment Receipt'),
    const ReceiptGap(4),
    // Full width and centred rather than a label/value pair: at 32 characters
    // a payment number is too long to share a line with its label.
    ReceiptText('No. ${payment.paymentNumber}', size: 20),
    const ReceiptDivider(),
    ReceiptPair('Date', payment.paymentDateBs),
    ReceiptPair('Consumer', payment.consumerName),
    const ReceiptDivider(),
    ReceiptPair(
      'Amount Paid',
      'Rs. ${payment.paidAmount.toStringAsFixed(0)}',
      size: 26,
      bold: true,
    ),
    const ReceiptDivider(),
    const ReceiptGap(6),
    const ReceiptText('Thank you!', size: 20),
    // Bottom margin to match the opening gap — without it the last line sits
    // flush against the torn edge.
    const ReceiptGap(16),
  ];
}

/// The ESC/POS write units for [payment], ready to hand to
/// `ThermalPrinterService.printReceipt`.
Future<List<List<int>>> buildPaymentReceiptBytes(WaterPaymentModel payment) {
  return buildEscPosReceipt(buildPaymentReceiptRows(payment));
}
