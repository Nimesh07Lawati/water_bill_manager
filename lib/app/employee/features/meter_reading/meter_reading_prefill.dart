import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart'; // update path
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';

/// Args passed to AddMeterReadingPage when arriving via QR scan.
/// Pre-fills and locks the household — and now the staff — fields.
class MeterReadingPrefill {
  const MeterReadingPrefill({
    required this.household,
    required this.previousReading,
    required this.amountPerUnit,
    this.waterRateSlabId = '',
    this.staff,
  });

  final HouseholdItem household;
  final double previousReading;
  final double amountPerUnit;

  /// The household's rate slab, from the transaction-details lookup. Empty
  /// when the server sent none, or when that lookup failed — the form then
  /// leaves the slab dropdown selectable instead of pre-filling it.
  final String waterRateSlabId;

  /// Resolved from the meter reading record's staffId. Null if that
  /// staff member couldn't be matched (e.g. not found in the fetched
  /// page — see StaffRepository.getStaffById) — in that case the staff
  /// field falls back to being selectable rather than locked.
  final StaffModel? staff;
}
