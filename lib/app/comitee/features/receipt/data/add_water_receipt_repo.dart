// lib/app/employee/data/water_receipt_repository.dart

import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';

abstract class AddWaterReceiptRepository {
  Future<Either<Failure, bool>> addWaterReceipt(AddWaterReceiptRequest request);
}

final addWaterReceiptRepositoryProvider = Provider<AddWaterReceiptRepository>((
  ref,
) {
  final apiClient = ref.watch(apiClientProvider);
  return AddWaterReceiptRepositoryImpl(apiClient);
});

class AddWaterReceiptRepositoryImpl implements AddWaterReceiptRepository {
  const AddWaterReceiptRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, bool>> addWaterReceipt(
    AddWaterReceiptRequest request,
  ) {
    return _apiClient.post<bool>(
      ApiConstants.addWaterReceipt, // add this key to ApiConstants
      data: request.toJson(),
      parser: (data) => true,
    );
  }
}
