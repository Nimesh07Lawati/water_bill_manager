// lib/app/comitee/features/activity/presentation/activity_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/features/activity/data/recent_activity.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_repo.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_repo.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_repo.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_repo.dart';

// lib/app/comitee/features/activity/presentation/recent_activity_notifier.dart

class ActivityNotifier extends AsyncNotifier<List<ActivityItem>> {
  static const _limit = 15;

  @override
  Future<List<ActivityItem>> build() => _fetch();

  Future<List<ActivityItem>> _fetch() async {
    final billingRepo = ref.read(waterBillingRepositoryProvider);
    final receiptRepo = ref.read(waterReceiptRepositoryProvider);
    final paymentRepo = ref.read(waterPaymentRepositoryProvider);
    final meterReadingRepo = ref.read(meterReadingRepositoryProvider);

    // Start all four requests immediately — they run concurrently —
    // but keep each Future's type distinct instead of forcing them
    // into one heterogeneous Future.wait list.
    final billingFuture = billingRepo.getWaterBilling();
    final receiptFuture = receiptRepo.getWaterReceipts();
    final paymentFuture = paymentRepo.getWaterPayments();
    final meterReadingFuture = meterReadingRepo.getRecentMeterReadings(
      pageSize: 15,
    );

    final billingResult = await billingFuture;
    final receiptResult = await receiptFuture;
    final paymentResult = await paymentFuture;
    final meterReadingResult = await meterReadingFuture;

    final items = <ActivityItem>[];

    billingResult.fold(
      (_) {},
      (data) =>
          items.addAll(data.items.map((b) => ActivityItem.fromBilling(b))),
    );
    receiptResult.fold(
      (_) {},
      (data) =>
          items.addAll(data.items.map((r) => ActivityItem.fromReceipt(r))),
    );
    paymentResult.fold(
      (_) {},
      (data) =>
          items.addAll(data.items.map((p) => ActivityItem.fromPayment(p))),
    );
    meterReadingResult.fold(
      (_) {},
      (data) =>
          items.addAll(data.items.map((m) => ActivityItem.fromMeterReading(m))),
    );

    items.sort((a, b) => b.date.compareTo(a.date));

    return items.take(_limit).toList();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetch);
  }
}

final activityNotifierProvider =
    AsyncNotifierProvider<ActivityNotifier, List<ActivityItem>>(
      ActivityNotifier.new,
    );
