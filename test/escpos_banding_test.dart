// The receipt printed blank while the paper still fed: the whole 441-row
// raster went out as one GS v 0 carrying 21 KB, and the transport paused
// mid-command every 512 bytes. The PT-210 abandoned the broken command, then
// obeyed the feed that followed it.
//
// These decode what the builder actually emits, so the two properties that
// fix stay fixed: no command is bigger than the printer can hold, and no
// command is ever split across writes.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/constants/enums/bill_status.dart';
import 'package:water_bill_manager/app/app_core/services/escpos_receipt.dart';
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/bill_receipt.dart';

Future<void> _loadFont(String family, List<int> weights) async {
  final loader = FontLoader(family);
  for (final weight in weights) {
    loader.addFont(
      File('assets/fonts/$family-$weight.ttf')
          .readAsBytes()
          .then((bytes) => bytes.buffer.asByteData()),
    );
  }
  await loader.load();
}

final _bill = WaterBillingModel(
  id: '1',
  billNumber: 'WB-20261122093451',
  houseHoldId: 'h1',
  consumerName: 'राजु राई',
  meterReadingId: 'm1',
  billingRuleId: 'r1',
  effectiveFrom: '',
  effectiveTo: '',
  billDate: '2083-08-06',
  previousReading: 90,
  currentReading: 120,
  consumption: 30,
  totalAmount: 300,
  outstandingAmount: 300,
  penaltyAmount: 0,
  discountAmount: 0,
  dueAmount: 0,
  billStatus: BillStatus.generated,
);

/// The `GS v 0` header inside a write unit, if there is one.
({int widthBytes, int height, int payload})? _raster(List<int> unit) {
  for (var i = 0; i < unit.length - 8; i++) {
    if (unit[i] == 0x1D && unit[i + 1] == 0x76 && unit[i + 2] == 0x30) {
      return (
        widthBytes: unit[i + 4] + unit[i + 5] * 256,
        height: unit[i + 6] + unit[i + 7] * 256,
        payload: unit.length - (i + 8),
      );
    }
  }
  return null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Inter', [400, 500, 600, 700, 800]);
    await _loadFont('NotoSansDevanagari', [400, 500, 600, 700, 800]);
  });

  test('no single command is bigger than the printer can hold', () async {
    final units = await buildBillReceiptBytes(_bill, ratePerUnit: 10);

    for (final unit in units) {
      expect(
        unit.length,
        lessThanOrEqualTo(2048),
        reason: 'a ${unit.length}-byte command is what used to be dropped',
      );
    }
  });

  test('every raster command declares exactly the payload it carries', () {
    // A mismatch leaves the printer waiting for bytes that never come, and it
    // then reads the next command as image data.
    return buildBillReceiptBytes(_bill, ratePerUnit: 10).then((units) {
      final rasters = units.map(_raster).nonNulls.toList();
      expect(rasters, isNotEmpty);

      for (final raster in rasters) {
        expect(raster.widthBytes, 48, reason: '384 dots / 8');
        expect(raster.height, lessThanOrEqualTo(kRasterBandHeight));
        expect(
          raster.payload,
          raster.widthBytes * raster.height,
          reason: 'declared size must match the bytes that follow',
        );
      }
    });
  });

  test('the bands tile the whole receipt, with nothing dropped', () async {
    final image = await ReceiptRaster.render(
      buildBillReceiptRows(_bill, ratePerUnit: 10),
    );
    final units = await buildBillReceiptBytes(_bill, ratePerUnit: 10);

    final total = units
        .map(_raster)
        .nonNulls
        .fold<int>(0, (sum, raster) => sum + raster.height);

    expect(
      total,
      image.height,
      reason: 'every dot row of the rendered receipt must be sent',
    );
  });

  test('the stream still opens with a reset and ends with a feed', () async {
    final units = await buildBillReceiptBytes(_bill, ratePerUnit: 10);

    expect(units.first.take(2), [0x1B, 0x40], reason: 'ESC @');
    expect(units.last.take(2), [0x1B, 0x64], reason: 'ESC d');
  });

  test('the closing feed clears the tear bar', () async {
    // Three lines was not enough: the print head sits well behind the bar, so
    // the last line of every slip stayed inside the printer and was torn off.
    final units = await buildBillReceiptBytes(_bill, ratePerUnit: 10);

    expect(units.last, [0x1B, 0x64, kTearOffFeedLines]);
    expect(
      kTearOffFeedLines,
      greaterThanOrEqualTo(5),
      reason: 'below ~18mm the tail does not clear the bar',
    );
  });

  test('the slip has a margin under its last line', () async {
    // Measured, not asserted on the row list: what matters is blank dot rows
    // at the bottom of the bitmap, whatever produces them.
    final image = await ReceiptRaster.render(
      buildBillReceiptRows(_bill, ratePerUnit: 10),
    );

    var blankRows = 0;
    for (var y = image.height - 1; y >= 0; y--) {
      var inked = false;
      for (var x = 0; x < image.width; x++) {
        if (image.getPixel(x, y).luminance < 128) {
          inked = true;
          break;
        }
      }
      if (inked) break;
      blankRows++;
    }

    expect(
      blankRows,
      greaterThanOrEqualTo(12),
      reason: 'the last line was sitting flush against the torn edge',
    );
  });

  test('the test page is plain text, so it isolates the image path', () async {
    final units = await buildTestPrint();

    expect(units.map(_raster).nonNulls, isEmpty);
    expect(
      units.expand((u) => u).toList(),
      containsAllInOrder('Printer test'.codeUnits),
    );
  });
}
