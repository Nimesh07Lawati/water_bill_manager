/// A single meter reading record.
class MeterReadingItem {
  const MeterReadingItem({
    required this.id,
    required this.householdId,
    required this.staffId,
    required this.previousReading,
    required this.currentReading,
    required this.consumptions,
    required this.readingDate,
    required this.amount,
    required this.isPaid,
  });

  final String id;
  final String householdId;
  final String staffId;
  final double previousReading;
  final double currentReading;
  final double consumptions;
  final String readingDate; // BS date, e.g. "2083-03-30"
  final double amount;
  final bool isPaid;

  factory MeterReadingItem.fromJson(Map<String, dynamic> json) {
    return MeterReadingItem(
      id: json['id'] as String? ?? '',
      householdId: json['householdId'] as String? ?? '',
      staffId: json['staffId'] as String? ?? '',
      previousReading: (json['previousReading'] as num?)?.toDouble() ?? 0,
      currentReading: (json['currentReading'] as num?)?.toDouble() ?? 0,
      consumptions: (json['consumptions'] as num?)?.toDouble() ?? 0,
      readingDate: json['readingDate'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      isPaid: json['isPaid'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'householdId': householdId,
    'staffId': staffId,
    'previousReading': previousReading,
    'currentReading': currentReading,
    'consumptions': consumptions,
    'readingDate': readingDate,
    'amount': amount,
    'isPaid': isPaid,
  };
}

/// Paginated container for meter reading items.
/// Assumes the list endpoint wraps items the same way as staff/household
/// (Items/TotalItems/PageIndex/... under a top-level Data object) — adjust
/// the key casing below if your API differs for this endpoint.
class MeterReadingListData {
  const MeterReadingListData({
    required this.items,
    required this.totalItems,
    required this.pageIndex,
    required this.pageSize,
    required this.totalPages,
    required this.firstPage,
    required this.lastPage,
    this.previousPage,
    this.nextPage,
  });

  final List<MeterReadingItem> items;
  final int totalItems;
  final int pageIndex;
  final int pageSize;
  final int totalPages;
  final int firstPage;
  final int lastPage;
  final int? previousPage;
  final int? nextPage;

  bool get hasNextPage => nextPage != null;
  bool get hasPreviousPage => previousPage != null;

  factory MeterReadingListData.fromJson(Map<String, dynamic> json) {
    return MeterReadingListData(
      items: (json['Items'] as List<dynamic>? ?? [])
          .map((e) => MeterReadingItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalItems: json['TotalItems'] as int? ?? 0,
      pageIndex: json['PageIndex'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 0,
      totalPages: json['TotalPages'] as int? ?? 1,
      firstPage: json['FirstPage'] as int? ?? 1,
      lastPage: json['LastPage'] as int? ?? 1,
      previousPage: json['PreviousPage'] as int?,
      nextPage: json['NextPage'] as int?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'Items': items.map((e) => e.toJson()).toList(),
    'TotalItems': totalItems,
    'PageIndex': pageIndex,
    'pageSize': pageSize,
    'TotalPages': totalPages,
    'FirstPage': firstPage,
    'LastPage': lastPage,
    'PreviousPage': previousPage,
    'NextPage': nextPage,
  };
}
