import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/employee/features/home/data/add_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/household/data/water_tariff_plan_model.dart';

abstract class HouseholdRepository {
  /// Fetches a paginated list of households, optionally filtered by [search].
  Future<Either<Failure, HouseholdData>> getHouseholdList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  });

  /// Creates a new household/consumer record.
  Future<Either<Failure, bool>> addHousehold(AddHouseholdRequest request);

  /// Fetches the list of available water tariff plans for the household form.
  Future<Either<Failure, List<WaterTariffPlan>>> filterWaterTariffPlans();
}

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return HouseholdRepositoryImpl(apiClient);
});

final householdByIdProvider = FutureProvider.family<HouseholdItem?, String>((
  ref,
  householdId,
) async {
  final repo = ref.watch(householdRepositoryProvider);

  Future<HouseholdItem?> findIn(Either<Failure, HouseholdData> result) async {
    return result.fold(
      (_) => null,
      (data) => data.items
          .where((HouseholdItem item) => item.id == householdId)
          .firstOrNull,
    );
  }

  final searched = await repo.getHouseholdList(
    pageSize: 5,
    search: householdId,
  );
  final match = await findIn(searched);
  if (match != null) return match;

  // Fallback: search didn't hit on id, pull a bigger unfiltered page.
  final all = await repo.getHouseholdList(pageSize: 200);
  return findIn(all);
});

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

class HouseholdRepositoryImpl implements HouseholdRepository {
  const HouseholdRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, HouseholdData>> getHouseholdList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  }) {
    return _apiClient.get<HouseholdData>(
      ApiConstants.filterHousehold, // add this key to ApiConstants
      queryParameters: {
        'PageIndex': pageIndex,
        'PageSize': pageSize,
        if (search != null && search.isNotEmpty) 'Search': search,
      },
      parser: (data) =>
          HouseholdData.fromJson(data['Data'] as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, bool>> addHousehold(AddHouseholdRequest request) {
    return _apiClient.post<bool>(
      ApiConstants.addHousehold, // add this key to ApiConstants
      data: request.toJson(),
      parser: (data) => true,
    );
  }

  @override
  Future<Either<Failure, List<WaterTariffPlan>>> filterWaterTariffPlans() {
    return _apiClient.get<List<WaterTariffPlan>>(
      ApiConstants.filterWaterTariffPlan, // add this key to ApiConstants
      parser: (data) => (data['Data']['Items'] as List)
          .map((e) => WaterTariffPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
