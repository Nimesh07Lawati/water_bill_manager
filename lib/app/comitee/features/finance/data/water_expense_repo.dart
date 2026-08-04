// lib/app/comitee/features/finance/data/water_expense_repository.dart

import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_expense_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_model.dart';

abstract class WaterExpenseRepository {
  Future<Either<Failure, PaginatedResult<WaterExpenseModel>>>
  getWaterExpenses();
  Future<Either<Failure, bool>> addWaterExpense(AddWaterExpenseRequest request);
}

final waterExpenseRepositoryProvider = Provider<WaterExpenseRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterExpenseRepositoryImpl(apiClient);
});

class WaterExpenseRepositoryImpl implements WaterExpenseRepository {
  WaterExpenseRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterExpenseModel>>>
  getWaterExpenses() {
    return _apiClient.get<PaginatedResult<WaterExpenseModel>>(
      ApiConstants.filterWaterExpenses, // add this key to ApiConstants
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterExpenseModel.fromJson,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> addWaterExpense(
    AddWaterExpenseRequest request,
  ) {
    return _apiClient.post<bool>(
      ApiConstants.addWaterExpenses, // add this key to ApiConstants
      data: request.toJson(),
      parser: (data) => true,
    );
  }
}
