// lib/features/finance/data/water_billing_repository.dart

import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/comitee/application_shell/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';

abstract class WaterBillingRepository {
  Future<Either<Failure, PaginatedResult<WaterBillingModel>>> getWaterBilling();
}

class WaterBillingRepositoryImpl implements WaterBillingRepository {
  WaterBillingRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterBillingModel>>>
  getWaterBilling() {
    return _apiClient.get<PaginatedResult<WaterBillingModel>>(
      ApiConstants.filterWaterBilling,
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterBillingModel.fromJson,
      ),
    );
  }
}

final waterBillingRepositoryProvider = Provider<WaterBillingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterBillingRepositoryImpl(apiClient);
});
