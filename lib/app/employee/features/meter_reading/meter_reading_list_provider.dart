import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_list_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_repo.dart'; // update path

/// Fetches the current meter reading for a single household, keyed by
/// householdId. Use `ref.watch(meterReadingByHouseholdProvider(householdId))`.
final meterReadingByHouseholdProvider =
    FutureProvider.family<MeterReadingItem, String>((ref, householdId) async {
      final repo = ref.read(meterReadingRepositoryProvider);
      final result = await repo.getMeterReadingByHousehold(householdId);
      return result.fold((failure) => throw failure, (item) => item);
    });
