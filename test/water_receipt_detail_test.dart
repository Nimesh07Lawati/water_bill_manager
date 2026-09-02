import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/constants/enums/bill_status.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';

/// Shaped like every other payload this API returns: PascalCase envelope
/// (Data / Items / StatusCode), camelCase record fields.
Map<String, dynamic> _camelResponse() => <String, dynamic>{
      'id': 'rcpt-1',
      'billNumber': 'BILL-0042',
      'householdId': 'hh-9',
      'consumerId': 'con-7',
      'consumerName': 'Ram Bahadur',
      'address': 'Letang-1, Morang',
      'contactNumber': '9852074339',
      'billDate': '2083.07.08',
      'previousReading': 120,
      'currentReading': 145,
      'consumption': 25,
      'totalAmount': 625,
      'paidAmount': 500,
      'outstandingAmount': 125,
      'billStatus': 2,
      'createdAt': '2026-08-14T09:31:00Z',
    };

void main() {
  group('WaterReceiptDetailModel.fromJson', () {
    test('reads camelCase fields — the casing this API actually sends', () {
      final detail = WaterReceiptDetailModel.fromJson(_camelResponse());

      expect(detail.consumerName, 'Ram Bahadur');
      expect(detail.billNumber, 'BILL-0042');
      expect(detail.address, 'Letang-1, Morang');
      expect(detail.contactNumber, '9852074339');
      expect(detail.billDate, '2083.07.08');
      expect(detail.previousReading, 120);
      expect(detail.currentReading, 145);
      expect(detail.consumption, 25);
      expect(detail.totalAmount, 625);
      expect(detail.paidAmount, 500);
      expect(detail.outstandingAmount, 125);
      expect(detail.billStatus, BillStatus.fromInt(2));
      expect(detail.createdAt.year, 2026);
    });

    test('the old PascalCase-only reader would have blanked every field', () {
      // Guards the actual bug: the lookups missed, each fell through to
      // its default, nothing threw — so the receipt printed empty.
      final blanked = WaterReceiptDetailModel.fromJson(<String, dynamic>{});

      expect(blanked.consumerName, '');
      expect(blanked.totalAmount, 0);
      expect(blanked.paidAmount, 0);
    });

    test('still accepts a PascalCase payload, in case the API sends one', () {
      final pascal = _camelResponse().map(
        (k, v) => MapEntry(k[0].toUpperCase() + k.substring(1), v),
      );
      final detail = WaterReceiptDetailModel.fromJson(pascal);

      expect(detail.consumerName, 'Ram Bahadur');
      expect(detail.paidAmount, 500);
      expect(detail.outstandingAmount, 125);
    });

    test('a mixed-casing payload still resolves every field', () {
      // WaterReceiptModel already reads one stray 'WaterPaymentId' among
      // camelCase siblings, so mixed responses are not hypothetical.
      final mixed = _camelResponse()
        ..remove('consumerName')
        ..['ConsumerName'] = 'Sita Devi';

      final detail = WaterReceiptDetailModel.fromJson(mixed);
      expect(detail.consumerName, 'Sita Devi');
      expect(detail.billNumber, 'BILL-0042');
    });

    test('ints and doubles both parse as amounts', () {
      final withDoubles = _camelResponse()
        ..['paidAmount'] = 500.5
        ..['consumption'] = 25.25;

      final detail = WaterReceiptDetailModel.fromJson(withDoubles);
      expect(detail.paidAmount, 500.5);
      expect(detail.consumption, 25.25);
    });
  });
}
