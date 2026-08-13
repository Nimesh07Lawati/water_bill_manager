import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_repo.dart';

/// Raw, unfiltered counts from the current water billing list.
/// No date/period filtering applied — reflects whatever getWaterBilling()
/// currently returns.
class WaterBillingCounts {
  const WaterBillingCounts({
    required this.total,
    required this.paid,
    required this.unpaid,
    required this.overdue,
  });

  factory WaterBillingCounts.fromItems(
    List<WaterBillingModel> items, {
    required int total,
  }) {
    var paid = 0;
    var unpaid = 0;
    var overdue = 0;
    for (final bill in items) {
      switch (bill.billStatus) {
        case BillStatus.paid:
          paid++;
        case BillStatus.unpaid:
          unpaid++;
        case BillStatus.overdue:
          overdue++;
      }
    }
    return WaterBillingCounts(
      total: total,
      paid: paid,
      unpaid: unpaid,
      overdue: overdue,
    );
  }

  final int total;
  final int paid;
  final int unpaid;
  final int overdue;
}

/// Fetches the water billing list and reduces it to counts.
/// Failure is preserved as the Left side so the UI can show an error state.
final waterBillingCountsProvider =
    FutureProvider.autoDispose<Either<Failure, WaterBillingCounts>>((
      ref,
    ) async {
      final repo = ref.watch(waterBillingRepositoryProvider);
      final result = await repo.getWaterBilling();
      return result.map(
        (paginated) => WaterBillingCounts.fromItems(
          paginated.items,
          // TODO: confirm this matches the actual field name on your
          // PaginatedResult class (seen as "TotalItems" in the raw JSON).
          total: paginated.totalItems,
        ),
      );
    });
