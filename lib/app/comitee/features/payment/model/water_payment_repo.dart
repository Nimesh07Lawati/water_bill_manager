// lib/app/comitee/features/payment/data/water_payment_repository.dart

import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/water_payment/data/add_water_payment_model.dart';

abstract class WaterPaymentRepository {
  Future<Either<Failure, PaginatedResult<WaterPaymentModel>>>
  getWaterPayments();

  Future<Either<Failure, bool>> addWaterPayment(AddWaterPaymentRequest request);
}

final waterPaymentRepositoryProvider = Provider<WaterPaymentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterPaymentRepositoryImpl(apiClient);
});

class WaterPaymentRepositoryImpl implements WaterPaymentRepository {
  WaterPaymentRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterPaymentModel>>>
  getWaterPayments() {
    return _apiClient.get<PaginatedResult<WaterPaymentModel>>(
      ApiConstants.filterWaterPayment, // add this key to ApiConstants
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterPaymentModel.fromJson,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> addWaterPayment(
    AddWaterPaymentRequest request,
  ) {
    return _apiClient.post<bool>(
      ApiConstants.addWaterPayment,
      data: request.toJson(),
      parser: (data) => true,
    );
  }
}
