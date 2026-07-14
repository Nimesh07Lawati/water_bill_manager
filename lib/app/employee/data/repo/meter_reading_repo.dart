import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';

import 'package:water_bill_manager/app/employee/data/model/meter_reading_list_model.dart';
import 'package:water_bill_manager/app/employee/data/model/meter_reading_model.dart'; // update path

abstract class MeterReadingRepository {
  /// Fetches the current meter reading for a single household.
  /// Confirmed API shape: GET .../MeterReading?HouseHoldId={id} returns a
  /// single flat JSON object at the root — no Data wrapper, no pagination,
  /// no array. This is a per-household lookup, not a list endpoint.
  Future<Either<Failure, MeterReadingItem>> getMeterReadingByHousehold(
    String householdId,
  );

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
  Future<Either<Failure, MeterReadingItem>> getMeterReadingByHousehold(
    String householdId,
  ) {
    return _apiClient.get<MeterReadingItem>(
      ApiConstants
          .filterMeterReading, // e.g. 'KhaneyPaniHouseHolds/MeterReading' — add this key to ApiConstants
      queryParameters: {'HouseHoldId': householdId},
      // Root-level object, not nested under 'Data' — parse directly.
      parser: (data) => MeterReadingItem.fromJson(data),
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
