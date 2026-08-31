import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_expense_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/add_water_income_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_mapper.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_mapper.dart';

/// Firestore returns exactly what was written, so a record saved through the
/// add form must survive being read straight back by the list model.
void main() {
  test('expense written by the form reads back intact', () {
    final written = AddWaterExpenseRequest(
      expensesDate: DateTime(2025, 6, 14),
      expenseCategoryId: 'pipeline-maintenance',
      expenseCategoryName: 'Pipeline Repair & Maintenance',
      amount: 4500,
      paymentMethod: PaymentMethod.cash,
      vendorName: 'Damak Hardware',
      description: 'Replaced 40m of feeder line',
    ).toJson();

    final read = WaterExpenseModel.fromJson({...written, 'id': 'doc1'});

    expect(read.category, 'Pipeline Repair & Maintenance');
    expect(read.expensesDate, '2025-06-14');
    expect(read.amount, 4500);
    expect(read.paymentMethod, PaymentMethod.cash.value);
    expect(read.vendorName, 'Damak Hardware');
    expect(read.description, 'Replaced 40m of feeder line');

    // The finance list groups by this — blank was the original symptom.
    expect(read.toFinanceEntry().category, 'Pipeline Repair & Maintenance');
  });

  test('income written by the form reads back intact', () {
    final written = AddWaterIncomeRequest(
      incomeDate: DateTime(2025, 6, 14),
      waterIncomeSourceId: 'water-tariff',
      waterIncomeSourceName: 'Water Tariff Collection',
      amount: 1200,
      paymentMethod: PaymentMethod.cash,
      description: 'Ward 4 collection',
    ).toJson();

    final read = WaterIncomeItem.fromJson({...written, 'id': 'doc1'});

    expect(read.waterIncomeSourceId, 'water-tariff');
    expect(read.waterIncomeSourceName, 'Water Tariff Collection');
    expect(read.incomeDate, '2025-06-14');
    expect(read.amount, 1200);
    expect(read.paymentMethod, PaymentMethod.cash.value);

    expect(read.toFinanceEntry().category, 'Water Tariff Collection');
  });

  test('expense orderBy field is actually present on every written record', () {
    // water_expense_repo orders by 'expensesDate'; Firestore silently drops
    // documents missing the ordered field, so a mismatch here would make new
    // expenses vanish from the list entirely.
    final written = AddWaterExpenseRequest(
      expensesDate: DateTime(2025, 1, 2),
      expenseCategoryId: 'staff-salary',
      expenseCategoryName: 'Staff Salary',
      amount: 1,
      paymentMethod: PaymentMethod.cash,
      vendorName: 'x',
    ).toJson();
    expect(written.containsKey('expensesDate'), isTrue);

    final income = AddWaterIncomeRequest(
      incomeDate: DateTime(2025, 1, 2),
      waterIncomeSourceId: 'donation',
      waterIncomeSourceName: 'Donation',
      amount: 1,
      paymentMethod: PaymentMethod.cash,
    ).toJson();
    expect(income.containsKey('incomeDate'), isTrue);
  });
}
