import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/employee/data/model/meter_reading_list_model.dart';
import 'package:water_bill_manager/app/employee/data/model/meter_reading_model.dart'; // update path

abstract class MeterReadingRepository {
  /// Fetches a paginated list of meter readings, optionally filtered by
  /// [search] and/or scoped to a specific [householdId].
  Future<Either<Failure, MeterReadingListData>> getMeterReadingList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
    String? householdId,
  });

  /// Records a new meter reading for a household.
  Future<Either<Failure, bool>> addMeterReading(AddMeterReadingRequest request);
}

final meterReadingRepositoryProvider = Provider<MeterReadingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MeterReadingRepositoryImpl(apiClient);
});

class MeterReadingRepositoryImpl implements MeterReadingRepository {
  final ApiClient _apiClient;
  const MeterReadingRepositoryImpl(this._apiClient);

  @override
  Future<Either<Failure, MeterReadingListData>> getMeterReadingList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
    String? householdId,
  }) {
    return _apiClient.get<MeterReadingListData>(
      ApiConstants.filterMeterReading, // add this key to ApiConstants
      queryParameters: {
        'PageIndex': pageIndex,
        'PageSize': pageSize,
        if (search != null && search.isNotEmpty) 'Search': search,
        if (householdId != null && householdId.isNotEmpty)
          'HouseholdId': householdId,
      },
      parser: (data) =>
          MeterReadingListData.fromJson(data['Data'] as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, bool>> addMeterReading(
    AddMeterReadingRequest request,
  ) {
    return _apiClient.post<bool>(
      ApiConstants.addMeterReading, // add this key to ApiConstants
      data: request.toJson(),
      parser: (data) => true,
    );
  }
}
