import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/consumer_statement_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_details_report_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_report_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/report_pdf.dart';

/// Every PDF starts with the %PDF-n.m magic number. Anything that renders
/// without it is not a document the printer or a viewer will accept.
void expectValidPdf(Uint8List bytes) {
  expect(bytes.length, greaterThan(500));
  expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
}

DueReports _dueReports({required int rows}) => DueReports(
      totalOutstandingAmount: 19500 * rows,
      totalConsumer: rows,
      totalOutStandingBillCount: rows * 2,
      totalItems: rows,
      items: [
        for (var i = 0; i < rows; i++)
          DueReportItem(
            houseHoldsId: 'hh-$i',
            consumerId: 'CONSUMER-JAL/202609-${i.toString().padLeft(4, '0')}',
            consumerName: 'Deepak Sampang $i',
            meterNumber: 'MTR-JAL-Bhadra-${i.toString().padLeft(4, '0')}',
            outStandingBillCount: 2,
            outStandingBillAmount: 19500,
            olderstBillDate: '2083-05-16',
            oldersDueDays: 45,
          ),
      ],
    );

ConsumerStatement _statement({required int rows}) => ConsumerStatement(
      houseHoldId: '7cea610f-f58e-4ca5-9ef5-d305949659e0',
      consumerName: 'Deepak Sampang',
      consumerId: 'CONSUMER-JAL/202609-0001',
      meterNumber: 'MTR-JAL-Bhadra-0005',
      totalBilled: 20000,
      totalPaid: 500,
      outStandingAmount: 19500,
      transactions: [
        for (var i = 0; i < rows; i++)
          ConsumerStatementTransaction(
            date: '2083-05-16',
            referenceNumber: 'WB-2026090111491$i',
            transactionType: 'Billing',
            description: 'Water bill for Bhadra, meter reading 150 to 156',
            debit: 1200,
            credit: 0,
            balance: 1200 * (i + 1),
          ),
      ],
    );

DueDetailsReport _dueDetails({required int rows}) => DueDetailsReport(
      houseHoldId: '7cea610f-f58e-4ca5-9ef5-d305949659e0',
      consumerId: 'CONSUMER-JAL/202609-0001',
      consumerName: 'Deepak Sampang',
      waterMeterNumber: 'MTR-JAL-Bhadra-0005',
      totalOutstanding: 19500,
      outstandingCount: rows,
      bills: [
        for (var i = 0; i < rows; i++)
          DueBill(
            billingId: 'bill-$i',
            billingNumber: 'WB-2026090111491$i',
            billingDate: '2083-05-16',
            totalAmount: 20000,
            paidAmount: 500,
            outStandingAmount: 19500,
            billStatus: 3,
            dueDays: 45,
          ),
      ],
    );

void main() {
  group('Due Report', () {
    test('renders a real document', () async {
      final bytes = await buildDueReportPdf(
        _dueReports(rows: 5),
        consumerName: 'All Consumers',
      ).save();
      expectValidPdf(bytes);
    });

    test('paginates rather than overflowing on a long list', () async {
      // MultiPage throws if content cannot be laid out, so 200 rows
      // rendering at all is the assertion that matters here.
      final bytes = await buildDueReportPdf(_dueReports(rows: 200)).save();
      expectValidPdf(bytes);
    });

    test('an empty report still produces a page', () async {
      final bytes = await buildDueReportPdf(_dueReports(rows: 0)).save();
      expectValidPdf(bytes);
    });
  });

  group('Consumer Statement', () {
    test('renders a real document', () async {
      final bytes = await buildConsumerStatementPdf(_statement(rows: 6)).save();
      expectValidPdf(bytes);
    });

    test('paginates a long transaction history', () async {
      final bytes =
          await buildConsumerStatementPdf(_statement(rows: 150)).save();
      expectValidPdf(bytes);
    });

    test('a consumer with no transactions still produces a page', () async {
      final bytes = await buildConsumerStatementPdf(_statement(rows: 0)).save();
      expectValidPdf(bytes);
    });
  });

  group('Due Details', () {
    test('renders a real document', () async {
      final bytes = await buildDueDetailsPdf(_dueDetails(rows: 8)).save();
      expectValidPdf(bytes);
    });

    test('paginates a long bill list', () async {
      final bytes = await buildDueDetailsPdf(_dueDetails(rows: 120)).save();
      expectValidPdf(bytes);
    });

    test('a consumer with no bills still produces a page', () async {
      final bytes = await buildDueDetailsPdf(_dueDetails(rows: 0)).save();
      expectValidPdf(bytes);
    });
  });

  test('more rows produce a larger document', () async {
    final small = await buildDueReportPdf(_dueReports(rows: 3)).save();
    final large = await buildDueReportPdf(_dueReports(rows: 120)).save();
    expect(large.length, greaterThan(small.length));
  });
}
