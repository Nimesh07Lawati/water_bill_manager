// lib/app/comitee/features/finance/data/water_income_source_repository.dart

import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_income_source_model.dart';

abstract class WaterIncomeSourceRepository {
  Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
  getIncomeSources();
}

final waterIncomeSourceRepositoryProvider =
    Provider<WaterIncomeSourceRepository>((ref) {
      final apiClient = ref.watch(apiClientProvider);
      return WaterIncomeSourceRepositoryImpl(apiClient);
    });

class WaterIncomeSourceRepositoryImpl implements WaterIncomeSourceRepository {
  WaterIncomeSourceRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
  getIncomeSources() {
    return _apiClient.get<PaginatedResult<WaterIncomeSourceModel>>(
      ApiConstants.filterWaterIncomeSource, // add this key to ApiConstants
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterIncomeSourceModel.fromJson,
      ),
    );
  }
}
