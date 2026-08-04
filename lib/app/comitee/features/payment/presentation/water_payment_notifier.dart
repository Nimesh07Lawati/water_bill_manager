// lib/app/comitee/features/payment/presentation/water_payment_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';

import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_repo.dart';

class WaterPaymentNotifier
    extends AsyncNotifier<PaginatedResult<WaterPaymentModel>> {
  @override
  Future<PaginatedResult<WaterPaymentModel>> build() => _fetch();

  Future<PaginatedResult<WaterPaymentModel>> _fetch() async {
    final repo = ref.read(waterPaymentRepositoryProvider);
    final result = await repo.getWaterPayments();
    return result.fold((failure) => throw failure, (data) => data);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetch);
  }
}

final waterPaymentNotifierProvider =
    AsyncNotifierProvider<
      WaterPaymentNotifier,
      PaginatedResult<WaterPaymentModel>
    >(WaterPaymentNotifier.new);
