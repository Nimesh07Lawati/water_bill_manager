// lib/app/comitee/features/activity/model/activity_item.dart

import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_list_model.dart';

enum ActivityType { billing, receipt, payment, meterReading }

class ActivityItem {
  const ActivityItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.date, // BS date string, e.g. "2083-08-02" — zero-padded
    required this.amount,
  });

  factory ActivityItem.fromBilling(WaterBillingModel bill) {
    return ActivityItem(
      type: ActivityType.billing,
      title: bill.consumerName,
      subtitle: 'Bill ${bill.billNumber} generated',
      date: bill.billDate,
      amount: bill.dueAmount,
    );
  }

  factory ActivityItem.fromReceipt(WaterReceiptModel receipt) {
    return ActivityItem(
      type: ActivityType.receipt,
      title: receipt.receiptNo,
      subtitle: 'Receipt issued',
      date: receipt.receiptDate,
      amount: null,
    );
  }

  factory ActivityItem.fromPayment(WaterPaymentModel payment) {
    return ActivityItem(
      type: ActivityType.payment,
      title: payment.consumerName,
      subtitle: 'Payment ${payment.paymentNumber} received',
      date: payment.paymentDateBs,
      amount: payment.paidAmount,
    );
  }

  factory ActivityItem.fromMeterReading(MeterReadingItem reading) {
    return ActivityItem(
      type: ActivityType.meterReading,
      title: 'Meter Reading',
      subtitle:
          'Reading: ${reading.currentReading.toStringAsFixed(0)} (consumed ${reading.consumptions.toStringAsFixed(0)})',
      date: reading.readingDate,
      amount: reading.amount,
    );
  }

  final ActivityType type;
  final String title;
  final String subtitle;
  final String date;
  final double? amount;
}
