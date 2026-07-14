import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/employee/data/model/meter_reading_model.dart'; // update path

abstract class MeterReadingRepository {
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
  @override
  Future<Either<Failure, bool>> addMeterReading(
    AddMeterReadingRequest request,
  ) {
    final payload = request.toJson();
    debugPrint('addMeterReading payload: $payload'); // 👈 add this

    return _apiClient.post<bool>(
      ApiConstants.addMeterReading,
      data: payload,
      parser: (data) => true,
    );
  }
}
