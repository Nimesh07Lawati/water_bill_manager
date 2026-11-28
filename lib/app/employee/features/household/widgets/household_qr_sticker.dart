// lib/app/employee/features/household/widgets/household_qr_sticker.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:water_bill_manager/app/app_core/constants/organisation.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/pdf_fonts.dart';
import 'package:water_bill_manager/app/app_core/services/escpos_receipt.dart';
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';

/// The sticker that goes on the meter: the server-issued QR, with the name
/// and meter number a reader needs to match code to house.
///
/// Both outputs print the *same* image the panel shows on screen — the
/// bytes come straight from the backend, so a printed sticker can never
/// disagree with what the app or the scanner expects.

/// Lays the sticker out for 58 mm thermal paper.
///
/// The QR is given 240 of the 384 printable dots. Smaller and the modules
/// of a dense code fall below one dot each; full width leaves no quiet zone,
/// and a QR without its margin is unreliable to scan.
List<ReceiptRow> buildQrStickerRows(HouseholdItem consumer, ui.Image qr) {
  return [
    const ReceiptGap(8),
    const ReceiptText(kOrganisationName, size: 26, bold: true),
    const ReceiptGap(6),
    ReceiptImage(qr),
    const ReceiptGap(6),
    ReceiptText(consumer.consumerName, size: 24, bold: true),
    ReceiptText('Meter ${consumer.meterNumber}'),
    const ReceiptGap(4),
    const ReceiptText('Scan to record a meter reading', size: 18),
    const ReceiptGap(16),
  ];
}

/// ESC/POS write units for the sticker, ready for
/// `ThermalPrinterService.printReceipt`.
Future<List<List<int>>> buildQrStickerBytes(
  HouseholdItem consumer,
  ui.Image qr,
) {
  return buildEscPosReceipt(buildQrStickerRows(consumer, qr));
}

/// The same sticker as an A6 PDF, for an office printer or a PDF saved to
/// hand to someone else.
Future<pw.Document> buildQrStickerPdf(
  HouseholdItem consumer,
  Uint8List qrBytes,
) async {
  await PdfFonts.ensureLoaded();
  final doc = pw.Document(theme: PdfFonts.theme);

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a6,
      build: (context) => pw.Center(
        child: pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            pw.Text(
              kOrganisationName,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 14),
            // Fixed size rather than full width: the printed code has to stay
            // large enough to scan, and a page-wide QR wastes the sticker.
            pw.SizedBox(
              width: 160,
              height: 160,
              child: pw.Image(pw.MemoryImage(qrBytes), fit: pw.BoxFit.contain),
            ),
            pw.SizedBox(height: 14),
            pw.Text(
              consumer.consumerName,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Meter ${consumer.meterNumber}',
              style: const pw.TextStyle(fontSize: 11),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Scan to record a meter reading',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      ),
    ),
  );

  return doc;
}

/// Decodes the QR bytes into the [ui.Image] the thermal path needs.
Future<ui.Image> decodeQrImage(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}
