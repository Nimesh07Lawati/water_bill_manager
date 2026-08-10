import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/household/data/water_tariff_plan_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart';

/// Fetches the water tariff plan options for the Add Household form.
final waterTariffPlansProvider = FutureProvider<List<WaterTariffPlan>>((
  ref,
) async {
  final repo = ref.watch(householdRepositoryProvider);
  final result = await repo.filterWaterTariffPlans();
  return result.fold(
    (failure) =>
        throw failure, // FutureProvider surfaces this as AsyncError automatically
    (plans) => plans,
  );
});
