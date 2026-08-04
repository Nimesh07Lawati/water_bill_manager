// lib/app/comitee/features/finance/presentation/water_income_source_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_income_source_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_income_source_repo.dart';

class WaterIncomeSourceNotifier
    extends AsyncNotifier<PaginatedResult<WaterIncomeSourceModel>> {
  @override
  Future<PaginatedResult<WaterIncomeSourceModel>> build() async {
    final repo = ref.read(waterIncomeSourceRepositoryProvider);
    final result = await repo.getIncomeSources();
    return result.fold((failure) => throw failure, (data) => data);
  }
}

final waterIncomeSourceNotifierProvider =
    AsyncNotifierProvider<
      WaterIncomeSourceNotifier,
      PaginatedResult<WaterIncomeSourceModel>
    >(WaterIncomeSourceNotifier.new);
