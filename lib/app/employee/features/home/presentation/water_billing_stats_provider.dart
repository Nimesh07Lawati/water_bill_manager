import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_repo.dart';

import '../../../../app_core/constants/enums/bill_status.dart';

/// Raw, unfiltered counts from the current water billing list.
/// No date/period filtering applied — reflects whatever getWaterBilling()
/// currently returns.
class WaterBillingCounts {
  const WaterBillingCounts({
    required this.total,
    required this.draft,
    required this.generated,
    required this.partiallyPaid,
    required this.paid,
    required this.overdue,
    required this.cancelled,
  });

  factory WaterBillingCounts.fromItems(
    List<WaterBillingModel> items, {
    required int total,
  }) {
    var draft = 0;
    var generated = 0;
    var partiallyPaid = 0;
    var paid = 0;
    var overdue = 0;
    var cancelled = 0;
    for (final bill in items) {
      switch (bill.billStatus) {
        case BillStatus.draft:
          draft++;
        case BillStatus.generated:
          generated++;
        case BillStatus.partiallyPaid:
          partiallyPaid++;
        case BillStatus.paid:
          paid++;
        case BillStatus.overdue:
          overdue++;
        case BillStatus.cancelled:
          cancelled++;
      }
    }
    return WaterBillingCounts(
      total: total,
      draft: draft,
      generated: generated,
      partiallyPaid: partiallyPaid,
      paid: paid,
      overdue: overdue,
      cancelled: cancelled,
    );
  }

  final int total;
  final int draft;
  final int generated;
  final int partiallyPaid;
  final int paid;
  final int overdue;
  final int cancelled;

  /// Convenience: bills that still need collection action —
  /// generated + partiallyPaid + overdue. Adjust if your dashboard
  /// defines "outstanding" differently.
  int get outstanding => generated + partiallyPaid + overdue;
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
