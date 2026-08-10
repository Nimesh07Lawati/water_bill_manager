/// Request payload for adding a new meter reading.
class AddMeterReadingRequest {
  AddMeterReadingRequest({
    required this.householdId,
    required this.staffId,
    required this.previousReading,
    required this.currentReading,
    required this.consumptions,
    required this.readingDate,
    required this.amount,
  });

  final String householdId;
  final String staffId;
  final double previousReading;
  final double currentReading;
  final double consumptions;
  final String readingDate; // BS date, e.g. "2083.07.08"
  final double amount;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'householdId': householdId,
    'staffId': staffId,
    'previousReading': previousReading,
    'currentReading': currentReading,
    'consumptions': consumptions,
    'readingDate': readingDate,
    'amount': amount,
  };

  factory AddMeterReadingRequest.fromJson(Map<String, dynamic> json) {
    return AddMeterReadingRequest(
      householdId: json['householdId'] as String? ?? '',
      staffId: json['staffId'] as String? ?? '',
      previousReading: (json['previousReading'] as num?)?.toDouble() ?? 0,
      currentReading: (json['currentReading'] as num?)?.toDouble() ?? 0,
      consumptions: (json['consumptions'] as num?)?.toDouble() ?? 0,
      readingDate: json['readingDate'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
    );
  }

  AddMeterReadingRequest copyWith({
    String? householdId,
    String? staffId,
    double? previousReading,
    double? currentReading,
    double? consumptions,
    String? readingDate,
    double? amount,
  }) {
    return AddMeterReadingRequest(
      householdId: householdId ?? this.householdId,
      staffId: staffId ?? this.staffId,
      previousReading: previousReading ?? this.previousReading,
      currentReading: currentReading ?? this.currentReading,
      consumptions: consumptions ?? this.consumptions,
      readingDate: readingDate ?? this.readingDate,
      amount: amount ?? this.amount,
    );
  }
}
