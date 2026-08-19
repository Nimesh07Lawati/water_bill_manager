// lib/app/comitee/features/receipt/data/water_receipt_repository.dart

import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_model.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';

abstract class WaterReceiptRepository {
  Future<Either<Failure, PaginatedResult<WaterReceiptModel>>>
  getWaterReceipts();

  Future<Either<Failure, WaterReceiptDetailModel>> addWaterReceipt(
    AddWaterReceiptRequest request,
  );
}

final waterReceiptRepositoryProvider = Provider<WaterReceiptRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterReceiptRepositoryImpl(apiClient);
});

class WaterReceiptRepositoryImpl implements WaterReceiptRepository {
  WaterReceiptRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterReceiptModel>>>
  getWaterReceipts() {
    return _apiClient.get<PaginatedResult<WaterReceiptModel>>(
      ApiConstants.filterWaterReceipt,
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterReceiptModel.fromJson,
      ),
    );
  }

  @override
  Future<Either<Failure, WaterReceiptDetailModel>> addWaterReceipt(
    AddWaterReceiptRequest request,
  ) {
    return _apiClient.post<WaterReceiptDetailModel>(
      ApiConstants.addWaterReceipt,
      data: request.toJson(),
      parser: (data) => WaterReceiptDetailModel.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
      ),
    );
  }
}
