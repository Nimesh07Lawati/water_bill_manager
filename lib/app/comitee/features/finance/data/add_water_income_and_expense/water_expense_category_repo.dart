// lib/app/comitee/features/finance/data/water_expense_category_repository.dart

import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_expense_category_model.dart';

abstract class WaterExpenseCategoryRepository {
  Future<Either<Failure, PaginatedResult<WaterExpenseCategoryModel>>>
  getExpenseCategories();
}

final waterExpenseCategoryRepositoryProvider =
    Provider<WaterExpenseCategoryRepository>((ref) {
      final apiClient = ref.watch(apiClientProvider);
      return WaterExpenseCategoryRepositoryImpl(apiClient);
    });

class WaterExpenseCategoryRepositoryImpl
    implements WaterExpenseCategoryRepository {
  WaterExpenseCategoryRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterExpenseCategoryModel>>>
  getExpenseCategories() {
    return _apiClient.get<PaginatedResult<WaterExpenseCategoryModel>>(
      ApiConstants.filterWaterExpensesCategory, // add this key to ApiConstants
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterExpenseCategoryModel.fromJson,
      ),
    );
  }
}
