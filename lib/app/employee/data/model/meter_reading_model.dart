/// Minimal request model — replace with your actual model if it differs.
class MeterReadingRequest {
  MeterReadingRequest({
    required this.meterNumber,
    required this.currentReading,
    required this.readingDate,
    this.notes,
  });

  final String meterNumber;
  final double currentReading;
  final String readingDate;
  final String? notes;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'meterNumber': meterNumber,
    'currentReading': currentReading,
    'readingDate': readingDate,
    'notes': notes,
  };
}
