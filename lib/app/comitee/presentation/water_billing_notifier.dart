// lib/features/finance/presentation/water_billing_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/comitee/data/water_bill/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/data/water_bill/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/data/water_bill/water_bill_repo.dart';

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
    AsyncNotifierProvider<
      WaterBillingNotifier,
      PaginatedResult<WaterBillingModel>
    >(WaterBillingNotifier.new);
