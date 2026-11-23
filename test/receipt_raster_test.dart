// The receipt that reaches a 58 mm Bluetooth printer is a bitmap, not text:
// the GOOJPRT PT-210's character ROM has no Devanagari, so a Nepali consumer
// name sent as ESC/POS text prints as blanks. These pin the two properties
// that make the raster path work — the width stays on the 8-dot boundary the
// ESC/POS packer needs, and the page is drawn dark-on-white rather than left
// transparent (which the printer's invert step would turn into solid black).

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:water_bill_manager/app/app_core/constants/enums/bill_status.dart';
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/bill_receipt.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/payment_receipt.dart';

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

WaterBillingModel _bill({required String consumerName}) => WaterBillingModel(
  id: '1',
  billNumber: 'WB-20261122093451',
  houseHoldId: 'h1',
  consumerName: consumerName,
  meterReadingId: 'm1',
  billingRuleId: 'r1',
  effectiveFrom: '2083-08-01',
  effectiveTo: '2083-08-30',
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

WaterPaymentModel _payment({required String consumerName}) =>
    WaterPaymentModel(
      id: '1',
      paymentNumber: 'PMT-20260901000512',
      houseHoldId: 'h1',
      consumerName: consumerName,
      paymentDate: '2083-05-17',
      paidAmount: 500,
    );

/// Share of pixels dark enough to fire the printer's head. The packer's
/// threshold is 127 on the inverted image, so "ink" here is luminance < 128.
double _inkRatio(img.Image image) {
  var ink = 0;
  for (final pixel in image) {
    if (pixel.luminance < 128) ink++;
  }
  return ink / (image.width * image.height);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Inter', [400, 500, 600, 700, 800]);
    await _loadFont('NotoSansDevanagari', [400, 500, 600, 700, 800]);
  });

  test('renders at the printer head width, on a 8-dot boundary', () async {
    final image = await ReceiptRaster.render(
      buildBillReceiptRows(_bill(consumerName: 'Raju Rai'), ratePerUnit: 10),
    );

    expect(image.width, 384);
    expect(image.width % 8, 0, reason: 'Generator._toRasterFormat blanks the '
        'image for widths that are not divisible by 8');
    expect(image.height, greaterThan(300));
  });

  test('draws dark text on a white page, not a black slab', () async {
    final image = await ReceiptRaster.render(
      buildBillReceiptRows(_bill(consumerName: 'Raju Rai'), ratePerUnit: 10),
    );

    final ink = _inkRatio(image);
    expect(ink, greaterThan(0.01), reason: 'nothing was drawn');
    expect(ink, lessThan(0.3), reason: 'the background came out dark');
  });

  test('a Devanagari consumer name adds glyphs, not blanks', () async {
    final latin = await ReceiptRaster.render(
      buildBillReceiptRows(_bill(consumerName: 'Raju Rai')),
    );
    final nepali = await ReceiptRaster.render(
      buildBillReceiptRows(_bill(consumerName: 'राजु राई')),
    );

    // Noto picks the name up through the fallback chain. Were it missing, the
    // row would render as tofu or nothing and the ink would not move.
    expect(_inkRatio(nepali), greaterThan(_inkRatio(latin) * 0.5));
    expect(_inkRatio(nepali), isNot(closeTo(_inkRatio(latin), 0.0001)));
  });

  test('the payment receipt shares the bill receipt geometry', () async {
    final bill = await ReceiptRaster.render(
      buildBillReceiptRows(_bill(consumerName: 'Deepak Sampang')),
    );
    final payment = await ReceiptRaster.render(
      buildPaymentReceiptRows(_payment(consumerName: 'दीपक साम्पाङ')),
    );

    expect(payment.width, bill.width);
    // Four fields against the bill's nine, so the slip is shorter — a cheap
    // guard against the payment rows silently picking up the bill's layout.
    expect(payment.height, lessThan(bill.height));

    final ink = _inkRatio(payment);
    expect(ink, greaterThan(0.01));
    expect(ink, lessThan(0.3));
  });
}
