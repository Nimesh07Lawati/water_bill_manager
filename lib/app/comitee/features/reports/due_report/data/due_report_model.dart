/// Model for GET /api/KhaneyPaniReport/DueReports?houseHoldId=... (houseHoldId optional)
library;

class DueReportItem {
  const DueReportItem({
    required this.houseHoldsId,
    required this.consumerId,
    required this.consumerName,
    required this.meterNumber,
    required this.outStandingBillCount,
    required this.outStandingBillAmount,
    required this.olderstBillDate,
    required this.oldersDueDays,
  });

  factory DueReportItem.fromJson(Map<String, dynamic> json) {
    return DueReportItem(
      houseHoldsId: json['houseHoldsId'] as String? ?? '',
      consumerId: json['consumerId'] as String? ?? '',
      consumerName: json['consumerName'] as String? ?? '',
      meterNumber: json['meterNumber'] as String? ?? '',
      outStandingBillCount: json['outStandingBillCount'] as int? ?? 0,
      outStandingBillAmount: (json['outStandingBillAmount'] as num?) ?? 0,
      olderstBillDate: json['olderstBillDate'] as String? ?? '',
      oldersDueDays: json['oldersDueDays'] as int? ?? 0,
    );
  }

  final String houseHoldsId;
  final String consumerId;
  final String consumerName;
  final String meterNumber;
  final int outStandingBillCount;
  final num outStandingBillAmount;
  final String olderstBillDate;
  final int oldersDueDays;
}

class DueReports {
  const DueReports({
    required this.totalOutstandingAmount,
    required this.totalConsumer,
    required this.totalOutStandingBillCount,
    required this.items,
    required this.totalItems,
  });

  factory DueReports.fromJson(Map<String, dynamic> json) {
    final dueReports = json['dueReports'] as Map<String, dynamic>? ?? const {};
    final rawItems = dueReports['Items'] as List<dynamic>? ?? [];
    return DueReports(
      // NOTE: API key is misspelled ("Outsanding"/"AMount") — kept as-is
      // to match the server response exactly.
      totalOutstandingAmount: (json['totalOutsandingAMount'] as num?) ?? 0,
      totalConsumer: json['totalConsumer'] as int? ?? 0,
      totalOutStandingBillCount: json['totalOutStandingBillCount'] as int? ?? 0,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(DueReportItem.fromJson)
          .toList(),
      totalItems: dueReports['TotalItems'] as int? ?? 0,
    );
  }

  final num totalOutstandingAmount;
  final int totalConsumer;
  final int totalOutStandingBillCount;
  final List<DueReportItem> items;
  final int totalItems;
}
