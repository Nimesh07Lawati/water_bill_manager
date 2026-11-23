// FilterWaterPayment returns a Gregorian date while every billing endpoint
// returns BS, so the payments list used to read "2026-09-01" directly under a
// bill dated "2083-08-06". These pin the conversion — including the two cases
// that matter most: a BS value must pass through untouched (double-converting
// would land ~56 years out), and an unreadable value must not be replaced with
// an invented date.

import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/utility/date_normalizer.dart';
import 'package:nepali_utils/nepali_utils.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/add_water_payment_model.dart';
import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';

WaterPaymentModel _payment(String date) => WaterPaymentModel(
  id: '1',
  paymentNumber: 'PAYMENTNUMBER',
  houseHoldId: 'h1',
  consumerName: 'Deepak Sampang',
  paymentDate: date,
  paidAmount: 500,
);

void main() {
  test('an AD payment date is shown in BS', () {
    final bs = _payment('2026-09-01').paymentDateBs;

    // 2026 AD falls in BS 2083; the exact day comes from nepali_utils rather
    // than being hand-computed here, so assert the shape and the year.
    expect(bs, matches(r'^\d{4}-\d{2}-\d{2}$'));
    expect(bs.startsWith('2083-'), isTrue, reason: 'got $bs');
    expect(bs, isNot('2026-09-01'));
  });

  test('a BS date is left alone rather than converted twice', () {
    // The billing endpoints already send BS. If this field ever starts doing
    // the same, the heuristic has to recognise it — converting again would
    // push the date to roughly 2140.
    expect(_payment('2083-08-06').paymentDateBs, '2083-08-06');
  });

  test('an unreadable date echoes the raw value, inventing nothing', () {
    expect(_payment('').paymentDateBs, '');
    expect(_payment('string').paymentDateBs, 'string');
  });

  test('the shared normalizer still says "Unknown date" by default', () {
    // Other callers (the finance mappers) rely on that wording; the fallback
    // is opt-in.
    expect(DateNormalizer.normalizeToBsString('string'), 'Unknown date');
  });

  test('the raw field is untouched, so the API shape stays pinned', () {
    // water_payment_receipt_test asserts against the live payload; the BS
    // value is derived, never written back over it.
    expect(_payment('2026-09-01').paymentDate, '2026-09-01');
  });

  // The add-payment form picks in BS but must still send AD.
  test('a BS date picked on the form is sent to the API as AD', () {
    // The form now shows the Nepali calendar, but AddWaterPayment stores
    // Gregorian — so the round trip has to land back on the same day.
    final picked = NepaliDateTime(2083, 5, 16);
    final request = AddWaterPaymentRequest(
      houseHoldId: 'h1',
      consumerName: 'Deepak Sampang',
      paymentDate: picked.toDateTime(),
      paidAmount: 500,
      paymentMethod: PaymentMethod.cash,
    );

    expect(request.toJson()['paymentDate'], '2026-09-01');

    // And the list screen turns it back into the date that was picked.
    expect(
      _payment('2026-09-01').paymentDateBs,
      '2083-05-16',
      reason: 'the BS value shown must match what the user chose',
    );
  });
}
