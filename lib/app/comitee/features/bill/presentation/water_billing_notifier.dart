// lib/features/finance/presentation/water_billing_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_repo.dart';

class WaterBillingNotifier
    extends AsyncNotifier<PaginatedResult<WaterBillingModel>> {
  @override
  Future<PaginatedResult<WaterBillingModel>> build() => _fetch();

  Future<PaginatedResult<WaterBillingModel>> _fetch() async {
    final repo = ref.read(waterBillingRepositoryProvider);
    final result = await repo.getWaterBilling();
    return result.fold((failure) => throw failure, (data) => data);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetch);
  }
}

final waterBillingNotifierProvider =
    AsyncNotifierProvider.autoDispose<
      WaterBillingNotifier,
      PaginatedResult<WaterBillingModel>
    >(
      WaterBillingNotifier.new,
      // Riverpod retries a failed build with exponential backoff by
      // default, which flips the state back to loading forever while the
      // API keeps failing. Surface the error instead and let the user
      // retry from the error view.
      retry: (retryCount, error) => null,
    );
