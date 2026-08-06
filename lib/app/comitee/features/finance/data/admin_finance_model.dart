enum TransactionType { income, expense }

class FinanceEntry {
  final String id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final TransactionType type;

  /// Set only when [date] couldn't be reliably parsed from the API's raw
  /// date string (e.g. bad data like the literal "string"). When present,
  /// the UI should show this instead of a formatted [date], since [date]
  /// is just a DateTime(1970) placeholder used to keep sorting/filtering
  /// from throwing — it is NOT a real date.
  final String? unparseableRawDate;
  final String? note;

  const FinanceEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.type,
    this.note,
    this.unparseableRawDate,
  });
}
