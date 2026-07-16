import 'package:water_bill_manager/app/employee/data/model/house_hold_model.dart';

/// Data resolved from a QR scan, used to pre-fill the add-reading form.
class MeterReadingPrefill {
  const MeterReadingPrefill({
    required this.household,
    required this.previousReading,
  });

  final HouseholdItem household;
  final double previousReading; // last record's currentReading, or 0 if none
}
