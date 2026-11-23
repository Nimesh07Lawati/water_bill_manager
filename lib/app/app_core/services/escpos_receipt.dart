// lib/app/app_core/services/escpos_receipt.dart

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';

/// Wraps a rendered receipt in the ESC/POS commands a 58 mm printer expects.
///
/// Every slip the app prints — bills, payment receipts — goes out the same
/// way: one raster image, because the printer's character ROM cannot draw
/// Devanagari (see [ReceiptRaster]). Callers only have to describe the rows.
Future<List<int>> buildEscPosReceipt(List<ReceiptRow> rows) async {
  final image = await ReceiptRaster.render(rows);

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
