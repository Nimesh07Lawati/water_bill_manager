import 'package:water_bill_manager/app/employee/data/model/house_hold_model.dart';

class MeterReadingPrefill {
  const MeterReadingPrefill({
    required this.household,
    required this.previousReading,
    required this.amountPerUnit,
  });

  final HouseholdItem household;
  final double previousReading;
  final double amountPerUnit;
}
