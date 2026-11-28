/// Details fetched right after a QR scan resolves a household: the
/// previous meter reading, the per-unit rate and the household's assigned
/// rate slab — everything the add-reading form needs to pre-fill itself.
class TransactionDetails {
  const TransactionDetails({
    required this.previousReading,
    required this.amountPerUnit,
    required this.waterRateSlabId,
  });

  final double previousReading;
  final double amountPerUnit;

  /// The rate slab assigned to this household, as a GUID. Empty when the
  /// server does not send one — an older record, or a household registered
  /// before slabs existed — in which case the form leaves the slab dropdown
  /// for the reader to fill in.
  ///
  /// This is the only endpoint that reports a household's slab: the
  /// household list API does not carry it.
  final String waterRateSlabId;

  // API returns these as strings (e.g. "500.0000", "100"), so parse
  // defensively via toString() rather than assuming num.
  factory TransactionDetails.fromJson(Map<String, dynamic> json) {
    return TransactionDetails(
      previousReading:
          double.tryParse(json['previousReading']?.toString() ?? '') ?? 0,
      amountPerUnit:
          double.tryParse(json['amountPerUnit']?.toString() ?? '') ?? 0,
      waterRateSlabId: json['waterRateSlabId']?.toString() ?? '',
    );
  }
}
