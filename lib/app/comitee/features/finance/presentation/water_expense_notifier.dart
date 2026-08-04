// lib/app/comitee/features/finance/presentation/water_expense_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_repo.dart';

class WaterExpenseNotifier
    extends AsyncNotifier<PaginatedResult<WaterExpenseModel>> {
  @override
  Future<PaginatedResult<WaterExpenseModel>> build() => _fetch();

  Future<PaginatedResult<WaterExpenseModel>> _fetch() async {
    final repo = ref.read(waterExpenseRepositoryProvider);
    final result = await repo.getWaterExpenses();
    return result.fold((failure) => throw failure, (data) => data);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetch);
  }
}

final waterExpenseNotifierProvider =
    AsyncNotifierProvider<
      WaterExpenseNotifier,
      PaginatedResult<WaterExpenseModel>
    >(WaterExpenseNotifier.new);
