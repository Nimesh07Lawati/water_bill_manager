// lib/app/comitee/features/finance/presentation/water_expense_category_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_expense_category_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_expense_category_repo.dart';

class WaterExpenseCategoryNotifier
    extends AsyncNotifier<PaginatedResult<WaterExpenseCategoryModel>> {
  @override
  Future<PaginatedResult<WaterExpenseCategoryModel>> build() async {
    final repo = ref.read(waterExpenseCategoryRepositoryProvider);
    final result = await repo.getExpenseCategories();
    return result.fold((failure) => throw failure, (data) => data);
  }
}

final waterExpenseCategoryNotifierProvider =
    AsyncNotifierProvider<
      WaterExpenseCategoryNotifier,
      PaginatedResult<WaterExpenseCategoryModel>
    >(WaterExpenseCategoryNotifier.new);
