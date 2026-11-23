// lib/app/app_core/services/escpos_receipt.dart

import 'dart:math' as math;

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:image/image.dart' as img;
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';

/// Dot rows per raster command.
///
/// The whole receipt used to go out as one `GS v 0` — 441 rows, 21 KB of
/// payload in a single command. The PT-210 cannot buffer that: it abandoned
/// the command part-way, resynced, found the trailing feed and advanced the
/// paper, which is why the roller turned and the slip came out blank.
///
/// 24 rows is 1,152 bytes of payload, about 3 mm of paper — small enough for
/// any of these printers to hold, and small enough that each command fits in
/// a single socket write.
const int kRasterBandHeight = 24;

/// A receipt as a list of *write units*.
///
/// Each entry is a complete ESC/POS command that must reach the printer in one
/// write. The split matters as much as the contents: a pause in the middle of
/// a raster command is what made the printer give up on it, so the transport
/// is never allowed to cut between these boundaries.
///
/// Every slip the app prints — bills, payment receipts — goes out as a raster,
/// because the printer's character ROM cannot draw Devanagari. See
/// [ReceiptRaster].
Future<List<List<int>>> buildEscPosReceipt(List<ReceiptRow> rows) async {
  final image = await ReceiptRaster.render(rows);

  final profile = await CapabilityProfile.load();
  final generator = Generator(PaperSize.mm58, profile);

  final units = <List<int>>[generator.reset()];

  // Consecutive GS v 0 commands butt together — each one advances the paper
  // by exactly its own height — so banding is invisible on the printed slip.
  for (var top = 0; top < image.height; top += kRasterBandHeight) {
    final height = math.min(kRasterBandHeight, image.height - top);
    units.add(
      generator.imageRaster(
        img.copyCrop(
          image,
          x: 0,
          y: top,
          width: image.width,
          height: height,
        ),
      ),
    );
  }

  // Feeds the slip past the tear bar. No cut command: the PT-210 has no
  // cutter, so GS V would just be ignored — or, on some clones, print as
  // stray characters.
  units.add(generator.feed(3));

  return units;
}

/// A short plain-text slip for checking a printer end to end.
///
/// Deliberately text rather than a raster: if this prints and a bill does not,
/// the fault is in the image path, not the connection. (It is ASCII-only for
/// the same reason — the character ROM has no Devanagari.)
Future<List<List<int>>> buildTestPrint() async {
  final profile = await CapabilityProfile.load();
  final generator = Generator(PaperSize.mm58, profile);

  return [
    [
      ...generator.reset(),
      ...generator.text(
        'Printer test',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      ),
      ...generator.text(
        'Text mode OK',
        styles: const PosStyles(align: PosAlign.center),
      ),
      ...generator.feed(3),
    ],
  ];
}
