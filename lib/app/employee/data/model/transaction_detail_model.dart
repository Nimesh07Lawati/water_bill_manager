/// Details fetched right after a QR scan resolves a household: the
/// previous meter reading and the per-unit rate, both needed to
/// pre-fill the add-reading form.
class TransactionDetails {
  const TransactionDetails({
    required this.previousReading,
    required this.amountPerUnit,
  });

  final double previousReading;
  final double amountPerUnit;

  // API returns these as strings (e.g. "500.0000", "100"), so parse
  // defensively via toString() rather than assuming num.
  factory TransactionDetails.fromJson(Map<String, dynamic> json) {
    return TransactionDetails(
      previousReading:
          double.tryParse(json['previousReading']?.toString() ?? '') ?? 0,
      amountPerUnit:
          double.tryParse(json['amountPerUnit']?.toString() ?? '') ?? 0,
    );
  }
}
