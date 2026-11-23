// Income and expense forms now pick in BS while the API keeps storing AD, the
// same split the add-payment form uses. The finance list reads these dates
// back through DateNormalizer, so a value sent in the wrong calendar would
// show up ~56 years out rather than failing loudly — hence the round trip.

import 'package:flutter_test/flutter_test.dart';
import 'package:nepali_utils/nepali_utils.dart';
import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
import 'package:water_bill_manager/app/app_core/utility/date_normalizer.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_expense_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/add_water_income_model.dart';

void main() {
  final picked = NepaliDateTime(2083, 5, 16);

  test('an income date picked in BS is sent as AD', () {
    final request = AddWaterIncomeRequest(
      incomeDate: picked.toDateTime(),
      waterIncomeSourceId: 'src-1',
      waterIncomeSourceName: 'Tap connection fee',
      amount: 1200,
      paymentMethod: PaymentMethod.cash,
    );

    expect(request.toJson()['incomeDate'], '2026-09-01');
  });

  test('an expense date picked in BS is sent as AD', () {
    final request = AddWaterExpenseRequest(
      expensesDate: picked.toDateTime(),
      expenseCategoryId: 'cat-1',
      expenseCategoryName: 'Pipe fittings',
      amount: 800,
      paymentMethod: PaymentMethod.cash,
      vendorName: 'Hardware Store',
    );

    expect(request.toJson()['expensesDate'], '2026-09-01');
  });

  test('the finance list reads it back as the day that was picked', () {
    // water_income_mapper / water_expense_mapper both run the stored value
    // through this, so what the user sees must match what they chose.
    expect(DateNormalizer.normalizeToBsString('2026-09-01'), '2083-05-16');
  });
}
