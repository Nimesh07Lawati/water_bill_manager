// lib/app/comitee/features/finance/data/water_income_repository.dart

import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/add_water_income_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';

abstract class WaterIncomeRepository {
  Future<Either<Failure, PaginatedResult<WaterIncomeModel>>> getWaterIncome();
  Future<Either<Failure, bool>> addWaterIncome(AddWaterIncomeRequest request);
}

final waterIncomeRepositoryProvider = Provider<WaterIncomeRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterIncomeRepositoryImpl(apiClient);
});

class WaterIncomeRepositoryImpl implements WaterIncomeRepository {
  WaterIncomeRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterIncomeModel>>> getWaterIncome() {
    return _apiClient.get<PaginatedResult<WaterIncomeModel>>(
      ApiConstants.filterWaterIncome, // add this key to ApiConstants
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterIncomeModel.fromJson,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> addWaterIncome(AddWaterIncomeRequest request) {
    return _apiClient.post<bool>(
      ApiConstants.addWaterIncome, // add this key to ApiConstants
      data: request.toJson(),
      parser: (data) => true,
    );
  }
}
