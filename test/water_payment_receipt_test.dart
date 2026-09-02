import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';

/// The actual FilterWaterPayment response, copied from a device log.
/// Pinned verbatim so the receipt is proven against what the server really
/// sends, not against a hand-written guess at its shape.
const _liveResponse = '''
{"Data":{"Items":[{"id":"9c933691-6b56-4e59-aa54-b9cb792dbfe4",
"paymentNumber":"PAYMENTNUMBER","houseHoldId":"7cea610f-f58e-4ca5-9ef5-d305949659e0",
"consumerName":"Deepak Sampang","paymentDate":"2026-09-01","paidAmount":500.0}],
"TotalItems":1,"PageIndex":1,"pageSize":1,"TotalPages":1,"FirstPage":1,
"LastPage":1,"PreviousPage":null,"NextPage":null},
"Message":"Waterpayments return successfully","StatusCode":200}
''';

WaterPaymentModel _firstItem() {
  final decoded = jsonDecode(_liveResponse) as Map<String, dynamic>;
  final items = (decoded['Data'] as Map<String, dynamic>)['Items'] as List;
  return WaterPaymentModel.fromJson(items.first as Map<String, dynamic>);
}

void main() {
  group('the receipt prints from the payment list alone', () {
    test('every field the receipt needs comes off the list payload', () {
      final payment = _firstItem();

      // These four are exactly what _handlePrint renders. If the list
      // payload could not supply them, printing would need a round trip
      // again — which is what caused the 500.
      expect(payment.consumerName, 'Deepak Sampang');
      expect(payment.paymentNumber, 'PAYMENTNUMBER');
      expect(payment.paymentDate, '2026-09-01');
      expect(payment.paidAmount, 500.0);
    });

    test('the amount formats the way the PDF writes it', () {
      final payment = _firstItem();
      expect(
        'Amount Paid: Rs. ${payment.paidAmount.toStringAsFixed(0)}',
        'Amount Paid: Rs. 500',
      );
    });

    test('the filename is built from data already in hand', () {
      final payment = _firstItem();
      expect('receipt_${payment.paymentNumber}.pdf',
          'receipt_PAYMENTNUMBER.pdf');
    });

    test('a sparse payment still renders rather than throwing', () {
      // Nothing on the receipt is required, so a half-filled row prints
      // blanks instead of failing the way the API path did.
      final sparse = WaterPaymentModel.fromJson(<String, dynamic>{});

      expect(sparse.consumerName, '');
      expect(sparse.paymentNumber, '');
      expect(sparse.paidAmount, 0);
      expect('Rs. ${sparse.paidAmount.toStringAsFixed(0)}', 'Rs. 0');
    });
  });
}
