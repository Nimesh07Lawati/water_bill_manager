// lib/app/comitee/features/reports/report_pdf.dart
//
// PDF rendering for the admin reports screen.
//
// Every builder here takes an already-fetched model and returns a
// document — no repository, no ref, no network. The reports screen has
// the data on screen before either button is enabled, so exporting is a
// pure local render. This is deliberate: a print button that performs a
// request is a print button that can fail on the server (see the water
// payment receipt, which used to POST before printing and returned 500).

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:water_bill_manager/app/app_core/constants/enums/bill_status.dart';
import 'package:water_bill_manager/app/comitee/features/reports/consumer_statement/consumer_statement_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_details_report_model.dart';
import 'package:water_bill_manager/app/comitee/features/reports/due_report/data/due_report_model.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/pdf_fonts.dart';

const _committee = 'Jalakanya Khaneypani';

/// Amounts print without a thousands separator to match how every other
/// PDF in the app renders money (`Rs. 1200`, not `Rs. 1,200`).
String _rs(num value) => 'Rs. ${value.toStringAsFixed(0)}';

// ── Due Report ───────────────────────────────────────────────────────────────

pw.Document buildDueReportPdf(DueReports report, {String? consumerName}) {
  final doc = pw.Document(theme: PdfFonts.theme);
  doc.addPage(
    pw.MultiPage(
      // Landscape: eight columns of names and amounts do not fit portrait
      // A4 without the meter numbers wrapping onto a second line.
      pageFormat: PdfPageFormat.a4.landscape,
      header: (context) => _header(
        'Due Report',
        subtitle: consumerName ?? 'All Consumers',
        context: context,
      ),
      build: (context) => [
        _summary([
          ('Consumers', '${report.totalConsumer}'),
          ('Outstanding Bills', '${report.totalOutStandingBillCount}'),
          ('Total Outstanding', _rs(report.totalOutstandingAmount)),
        ]),
        pw.SizedBox(height: 14),
        if (report.items.isEmpty)
          _empty('No outstanding dues.')
        else
          _table(
            columns: const [
              'Consumer',
              'Consumer ID',
              'Meter No.',
              'Bills',
              'Outstanding',
              'Oldest Bill',
              'Days',
            ],
            widths: const {
              0: pw.FlexColumnWidth(3),
              1: pw.FlexColumnWidth(2.4),
              2: pw.FlexColumnWidth(2.4),
              3: pw.FlexColumnWidth(1),
              4: pw.FlexColumnWidth(1.8),
              5: pw.FlexColumnWidth(1.8),
              6: pw.FlexColumnWidth(1),
            },
            rows: [
              for (final item in report.items)
                [
                  item.consumerName,
                  item.consumerId,
                  item.meterNumber,
                  '${item.outStandingBillCount}',
                  _rs(item.outStandingBillAmount),
                  item.olderstBillDate,
                  '${item.oldersDueDays}',
                ],
            ],
            numericFrom: 3,
          ),
      ],
      footer: _footer,
    ),
  );
  return doc;
}

// ── Consumer Statement ───────────────────────────────────────────────────────

pw.Document buildConsumerStatementPdf(ConsumerStatement statement) {
  final doc = pw.Document(theme: PdfFonts.theme);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      header: (context) => _header(
        'Consumer Statement',
        subtitle: statement.consumerName,
        context: context,
      ),
      build: (context) => [
        _keyValues([
          ('Consumer', statement.consumerName),
          ('Consumer ID', statement.consumerId),
          ('Meter Number', statement.meterNumber),
        ]),
        pw.SizedBox(height: 12),
        _summary([
          ('Total Billed', _rs(statement.totalBilled)),
          ('Total Paid', _rs(statement.totalPaid)),
          ('Outstanding', _rs(statement.outStandingAmount)),
        ]),
        pw.SizedBox(height: 14),
        if (statement.transactions.isEmpty)
          _empty('No transactions on record.')
        else
          _table(
            columns: const [
              'Date',
              'Reference',
              'Type',
              'Description',
              'Debit',
              'Credit',
              'Balance',
            ],
            widths: const {
              0: pw.FlexColumnWidth(1.6),
              1: pw.FlexColumnWidth(2.2),
              2: pw.FlexColumnWidth(1.8),
              3: pw.FlexColumnWidth(3),
              4: pw.FlexColumnWidth(1.5),
              5: pw.FlexColumnWidth(1.5),
              6: pw.FlexColumnWidth(1.6),
            },
            rows: [
              for (final t in statement.transactions)
                [
                  t.date,
                  t.referenceNumber,
                  t.transactionType,
                  t.description,
                  _rs(t.debit),
                  _rs(t.credit),
                  _rs(t.balance),
                ],
            ],
            numericFrom: 4,
          ),
      ],
      footer: _footer,
    ),
  );
  return doc;
}

// ── Due Details ──────────────────────────────────────────────────────────────

pw.Document buildDueDetailsPdf(DueDetailsReport report) {
  final doc = pw.Document(theme: PdfFonts.theme);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      header: (context) => _header(
        'Due Details',
        subtitle: report.consumerName,
        context: context,
      ),
      build: (context) => [
        _keyValues([
          ('Consumer', report.consumerName),
          ('Consumer ID', report.consumerId),
          ('Meter Number', report.waterMeterNumber),
        ]),
        pw.SizedBox(height: 12),
        _summary([
          ('Outstanding Bills', '${report.outstandingCount}'),
          ('Total Outstanding', _rs(report.totalOutstanding)),
        ]),
        pw.SizedBox(height: 14),
        if (report.bills.isEmpty)
          _empty('No bills on record.')
        else
          _table(
            columns: const [
              'Bill Number',
              'Bill Date',
              'Status',
              'Total',
              'Paid',
              'Outstanding',
              'Days',
            ],
            widths: const {
              0: pw.FlexColumnWidth(2.6),
              1: pw.FlexColumnWidth(1.8),
              2: pw.FlexColumnWidth(2),
              3: pw.FlexColumnWidth(1.5),
              4: pw.FlexColumnWidth(1.5),
              5: pw.FlexColumnWidth(1.8),
              6: pw.FlexColumnWidth(1),
            },
            rows: [
              for (final bill in report.bills)
                [
                  bill.billingNumber,
                  bill.billingDate,
                  BillStatus.fromInt(bill.billStatus).label,
                  _rs(bill.totalAmount),
                  _rs(bill.paidAmount),
                  _rs(bill.outStandingAmount),
                  '${bill.dueDays}',
                ],
            ],
            numericFrom: 3,
          ),
      ],
      footer: _footer,
    ),
  );
  return doc;
}

// ── Shared chrome ────────────────────────────────────────────────────────────

pw.Widget _header(
  String title, {
  required String subtitle,
  required pw.Context context,
}) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 12),
    padding: const pw.EdgeInsets.only(bottom: 8),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(width: 0.8)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              _committee,
              style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 2),
            pw.Text(title, style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
        pw.Text(subtitle, style: const pw.TextStyle(fontSize: 10)),
      ],
    ),
  );
}

pw.Widget _footer(pw.Context context) {
  return pw.Container(
    alignment: pw.Alignment.centerRight,
    margin: const pw.EdgeInsets.only(top: 8),
    child: pw.Text(
      'Page ${context.pageNumber} of ${context.pagesCount}',
      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
    ),
  );
}

/// Boxed totals across the top of a report.
pw.Widget _summary(List<(String, String)> stats) {
  return pw.Row(
    children: [
      for (final (label, value) in stats)
        pw.Expanded(
          child: pw.Container(
            margin: const pw.EdgeInsets.only(right: 8),
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(width: 0.5, color: PdfColors.grey500),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  label,
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  value,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

pw.Widget _keyValues(List<(String, String)> rows) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final (label, value) in rows)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 3),
          child: pw.Row(
            children: [
              pw.SizedBox(
                width: 90,
                child: pw.Text(
                  label,
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
              pw.Text(
                value,
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

pw.Widget _empty(String message) {
  return pw.Container(
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.symmetric(vertical: 30),
    child: pw.Text(
      message,
      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
    ),
  );
}

/// [numericFrom] is the first column index that holds a number — those
/// are right-aligned so the amounts line up down the page.
pw.Widget _table({
  required List<String> columns,
  required List<List<String>> rows,
  required Map<int, pw.TableColumnWidth> widths,
  required int numericFrom,
}) {
  pw.Widget cell(String text, int column, {required bool isHeader}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      child: pw.Text(
        text,
        textAlign: column >= numericFrom
            ? pw.TextAlign.right
            : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: isHeader ? 9 : 8.5,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  return pw.Table(
    columnWidths: widths,
    border: pw.TableBorder.symmetric(
      inside: const pw.BorderSide(width: 0.3, color: PdfColors.grey400),
    ),
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey300),
        children: [
          for (var i = 0; i < columns.length; i++)
            cell(columns[i], i, isHeader: true),
        ],
      ),
      for (var r = 0; r < rows.length; r++)
        pw.TableRow(
          decoration: r.isOdd
              ? const pw.BoxDecoration(color: PdfColors.grey100)
              : null,
          children: [
            for (var i = 0; i < rows[r].length; i++)
              cell(rows[r][i], i, isHeader: false),
          ],
        ),
    ],
  );
}
