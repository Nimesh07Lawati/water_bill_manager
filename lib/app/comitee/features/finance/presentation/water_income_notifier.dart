// lib/app/comitee/features/finance/presentation/water_income_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_repo.dart';

class WaterIncomeNotifier
    extends AsyncNotifier<PaginatedResult<WaterIncomeModel>> {
  @override
  Future<PaginatedResult<WaterIncomeModel>> build() => _fetch();

  Future<PaginatedResult<WaterIncomeModel>> _fetch() async {
    final repo = ref.read(waterIncomeRepositoryProvider);
    final result = await repo.getWaterIncome();
    return result.fold((failure) => throw failure, (data) => data);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetch);
  }
}

final waterIncomeNotifierProvider =
    AsyncNotifierProvider<
      WaterIncomeNotifier,
      PaginatedResult<WaterIncomeModel>
    >(WaterIncomeNotifier.new);
