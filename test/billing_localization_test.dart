// The language pill flips `localeProvider`, which rebuilds `stringsProvider`
// — but a screen only changes language if it actually reads from it. The
// billing, payments and consumer-list pages were built with English literals,
// so the toggle moved the pill and nothing else. These pin the strings those
// screens now depend on: an entry that is identical in both factories is
// almost always one that was added to AppStrings.en() and forgotten in ne().

import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/constants/enums/bill_status.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_strings.dart';

void main() {
  final en = AppStrings.en();
  final ne = AppStrings.ne();

  test('every label on these three screens is translated', () {
    final pairs = <String, (String, String)>{
      'waterBilling': (en.waterBilling, ne.waterBilling),
      'waterPayments': (en.waterPayments, ne.waterPayments),
      'consumerName': (en.consumerName, ne.consumerName),
      'billNumber': (en.billNumber, ne.billNumber),
      'status': (en.status, ne.status),
      'previousReading': (en.previousReading, ne.previousReading),
      'currentReading': (en.currentReading, ne.currentReading),
      'consumption': (en.consumption, ne.consumption),
      'ratePerUnit': (en.ratePerUnit, ne.ratePerUnit),
      'totalAmount': (en.totalAmount, ne.totalAmount),
      'amountDue': (en.amountDue, ne.amountDue),
      'paymentNumber': (en.paymentNumber, ne.paymentNumber),
      'amountPaid': (en.amountPaid, ne.amountPaid),
      'printBill': (en.printBill, ne.printBill),
      'printReceipt': (en.printReceipt, ne.printReceipt),
      'noBillsFound': (en.noBillsFound, ne.noBillsFound),
      'noPaymentsFound': (en.noPaymentsFound, ne.noPaymentsFound),
      'location': (en.location, ne.location),
      'contact': (en.contact, ne.contact),
      'showOnMap': (en.showOnMap, ne.showOnMap),
      'noLocationSaved': (en.noLocationSaved, ne.noLocationSaved),
      'retry': (en.retry, ne.retry),
      'somethingWentWrong': (en.somethingWentWrong, ne.somethingWentWrong),
      // Dashboard tiles and section cards.
      'households': (en.households, ne.households),
      'thisMonth': (en.thisMonth, ne.thisMonth),
      'payment': (en.payment, ne.payment),
      'payments': (en.payments, ne.payments),
      'oldDues': (en.oldDues, ne.oldDues),
      'overdue': (en.overdue, ne.overdue),
      'receipts': (en.receipts, ne.receipts),
      'actionChat': (en.actionChat, ne.actionChat),
      'actionAddIncome': (en.actionAddIncome, ne.actionAddIncome),
      'actionAddExpense': (en.actionAddExpense, ne.actionAddExpense),
      'actionAddPayment': (en.actionAddPayment, ne.actionAddPayment),
      'actionAddReading': (en.actionAddReading, ne.actionAddReading),
      'actionAddHousehold': (en.actionAddHousehold, ne.actionAddHousehold),
      'consumersSubtitle': (en.consumersSubtitle, ne.consumersSubtitle),
      'financeSubtitle': (en.financeSubtitle, ne.financeSubtitle),
      'reportsSubtitle': (en.reportsSubtitle, ne.reportsSubtitle),
      'householdsSubtitle': (en.householdsSubtitle, ne.householdsSubtitle),
      'billsSubtitle': (en.billsSubtitle, ne.billsSubtitle),
      'paymentsSubtitle': (en.paymentsSubtitle, ne.paymentsSubtitle),
      'receiptsSubtitle': (en.receiptsSubtitle, ne.receiptsSubtitle),
    };

    for (final entry in pairs.entries) {
      final (english, nepali) = entry.value;
      expect(
        nepali,
        isNot(english),
        reason: '${entry.key} is still English in AppStrings.ne()',
      );
      expect(nepali, isNotEmpty, reason: '${entry.key} is blank in Nepali');
    }
  });

  test('every bill status has a Nepali label', () {
    for (final status in BillStatus.values) {
      expect(
        status.localized(ne),
        isNot(status.localized(en)),
        reason: '${status.name} is untranslated',
      );
    }
    // The English side still has to match the enum's own label, because the
    // PDF and thermal receipt print `label` rather than going through
    // AppStrings.
    for (final status in BillStatus.values) {
      expect(status.localized(en), status.label);
    }
  });

  test('figures switch script along with the labels', () {
    expect(en.formatNumber(120), '120');
    expect(ne.formatNumber(120), '१२०');
    expect(en.formatAmount(124500), 'Rs. 1,24,500');
    expect(ne.formatAmount(124500), 'Rs. १,२४,५००');
  });

  test('the interpolated strings keep their inserted values', () {
    expect(en.noLocationFor('Raju Rai'), contains('Raju Rai'));
    expect(ne.noLocationFor('राजु राई'), contains('राजु राई'));
    expect(en.wardAndTole('1', 'Letang'), 'Ward 1, Letang');
    expect(ne.wardAndTole('१', 'लेटाङ'), contains('१'));
  });

  test('the two-line action labels keep their line break in both', () {
    // DashboardQuickAction renders these at maxLines: 2 — a translation that
    // lost the \n would be ellipsised to a single word on the tile.
    for (final pair in [
      (en.actionAddIncome, ne.actionAddIncome),
      (en.actionAddExpense, ne.actionAddExpense),
      (en.actionAddPayment, ne.actionAddPayment),
      (en.actionAddReading, ne.actionAddReading),
      (en.actionAddHousehold, ne.actionAddHousehold),
    ]) {
      expect(pair.$1, contains('\n'));
      expect(pair.$2, contains('\n'));
    }
  });
}
