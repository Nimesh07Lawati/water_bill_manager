// lib/app/comitee/features/bill/presentation/bill_receipt.dart

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/painting.dart' show TextAlign;
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';

/// Printed at the top of every receipt. Matches the heading on the bill card
/// and in the PDF.
const String kOrganisationName = 'Jalakanya Khaneypani';

/// Rates rarely land on whole rupees — Rs. 300 over 8 kL is 37.5 — so keep two
/// decimals unless the value is exact, rather than rounding away the part that
/// explains the total.
String formatRatePerUnit(double rate) {
  return rate == rate.roundToDouble()
      ? rate.toStringAsFixed(0)
      : rate.toStringAsFixed(2);
}

/// The bill laid out for 58 mm paper: one column, short labels, and the amount
/// due given the largest type on the slip.
List<ReceiptRow> buildBillReceiptRows(
  WaterBillingModel bill, {
  double? ratePerUnit,
}) {
  return [
    const ReceiptGap(8),
    const ReceiptText(kOrganisationName, size: 30, bold: true),
    const ReceiptText('Water Bill'),
    const ReceiptGap(4),
    // Full width and centred rather than a label/value pair: at 32 characters
    // a bill number is too long to share a line with its label.
    ReceiptText('Bill No. ${bill.billNumber}', size: 20),
    const ReceiptDivider(),
    ReceiptPair('Date', bill.billDate),
    ReceiptPair('Consumer', bill.consumerName),
    ReceiptPair('Status', bill.billStatus.label),
    const ReceiptDivider(),
    ReceiptPair('Prev. Reading', bill.previousReading.toStringAsFixed(0)),
    ReceiptPair('Curr. Reading', bill.currentReading.toStringAsFixed(0)),
    ReceiptPair('Consumption', '${bill.consumption.toStringAsFixed(0)} kL'),
    if (ratePerUnit != null)
      ReceiptPair('Rate / kL', 'Rs. ${formatRatePerUnit(ratePerUnit)}'),
    const ReceiptDivider(),
    ReceiptPair('Total Amount', 'Rs. ${bill.totalAmount.toStringAsFixed(0)}'),
    const ReceiptGap(4),
    ReceiptPair(
      'Amount Due',
      'Rs. ${bill.outstandingAmount.toStringAsFixed(0)}',
      size: 26,
      bold: true,
    ),
    const ReceiptDivider(),
    const ReceiptGap(6),
    const ReceiptText('Thank you!', size: 20, align: TextAlign.center),
  ];
}

/// The ESC/POS byte stream for [bill], ready to hand to
/// `ThermalPrinterService.printBytes`.
Future<List<int>> buildBillReceiptBytes(
  WaterBillingModel bill, {
  double? ratePerUnit,
}) async {
  final image = await ReceiptRaster.render(
    buildBillReceiptRows(bill, ratePerUnit: ratePerUnit),
  );

  final profile = await CapabilityProfile.load();
  final generator = Generator(PaperSize.mm58, profile);

  return [
    ...generator.reset(),
    ...generator.imageRaster(image),
    // Feeds the slip past the tear bar. No cut command: the PT-210 has no
    // cutter, so GS V would just be ignored — or, on some clones, print as
    // stray characters.
    ...generator.feed(3),
  ];
}
