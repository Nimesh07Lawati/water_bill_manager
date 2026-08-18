/// Top-level API response wrapper for the water income list endpoint.
class WaterIncomeListResponse {
  WaterIncomeListResponse({
    required this.data,
    required this.message,
    required this.statusCode,
  });

  factory WaterIncomeListResponse.fromJson(Map<String, dynamic> json) {
    return WaterIncomeListResponse(
      data: WaterIncomeData.fromJson(
        json['Data'] as Map<String, dynamic>? ?? const <String, dynamic>{},
      ),
      message: json['Message'] as String? ?? '',
      statusCode: json['StatusCode'] as int? ?? 0,
    );
  }

  final WaterIncomeData data;
  final String message;
  final int statusCode;

  bool get isSuccess => statusCode == 200;
}

/// Paginated container for water income items.
class WaterIncomeData {
  WaterIncomeData({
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

  factory WaterIncomeData.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems =
        json['Items'] as List<dynamic>? ?? <dynamic>[];
    return WaterIncomeData(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(WaterIncomeItem.fromJson)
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

  final List<WaterIncomeItem> items;
  final int totalItems;
  final int pageIndex;
  final int pageSize;
  final int totalPages;
  final int firstPage;
  final int lastPage;
  final int? previousPage;
  final int? nextPage;
}

/// A single water income (payment received) record.
class WaterIncomeItem {
  WaterIncomeItem({
    required this.id,
    required this.voucherNo,
    required this.incomeDate,
    required this.waterIncomeSourceId,
    required this.waterIncomeSourceName,
    required this.amount,
    required this.paymentMethod,
    required this.description,
  });

  factory WaterIncomeItem.fromJson(Map<String, dynamic> json) {
    return WaterIncomeItem(
      id: json['id'] as String? ?? '',
      voucherNo: json['voucherNo'] as String? ?? '',
      incomeDate: json['incomeDate'] as String? ?? '',
      waterIncomeSourceId: json['waterIncomeSourceId'] as String? ?? '',
      waterIncomeSourceName: json['waterincomeSourceName'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['paymentMethods'] as int? ?? 0,
      description: json['description'] as String? ?? '',
    );
  }

  final String id;
  final String voucherNo;
  final String incomeDate; // "2026-08-06" — ISO date string
  final String waterIncomeSourceId;
  final String waterIncomeSourceName;
  final double amount;
  final int paymentMethod; // enum on the backend — confirm the mapping below
  final String description;
}
