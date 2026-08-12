/// Model for GET /api/KhaneyPaniReport/DueDetailsReport?houseHoldId=...
library;

class DueBill {
  const DueBill({
    required this.billingId,
    required this.billingNumber,
    required this.billingDate,
    required this.totalAmount,
    required this.paidAmount,
    required this.outStandingAmount,
    required this.billStatus,
    required this.dueDays,
  });

  factory DueBill.fromJson(Map<String, dynamic> json) {
    return DueBill(
      billingId: json['billingId'] as String? ?? '',
      billingNumber: json['billingNumber'] as String? ?? '',
      billingDate: json['billingDate'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?) ?? 0,
      paidAmount: (json['paidAmount'] as num?) ?? 0,
      outStandingAmount: (json['outStandingAmount'] as num?) ?? 0,
      // NOTE: API returns these with capital first letters, unlike the
      // other fields in this same object — kept as-is to match exactly.
      billStatus: json['BillStatus'] as int? ?? 0,
      dueDays: json['DueDays'] as int? ?? 0,
    );
  }

  final String billingId;
  final String billingNumber;
  final String billingDate;
  final num totalAmount;
  final num paidAmount;
  final num outStandingAmount;
  final int billStatus;
  final int dueDays;
}

class DueDetailsReport {
  const DueDetailsReport({
    required this.houseHoldId,
    required this.consumerId,
    required this.consumerName,
    required this.waterMeterNumber,
    required this.totalOutstanding,
    required this.outstandingCount,
    required this.bills,
  });

  factory DueDetailsReport.fromJson(Map<String, dynamic> json) {
    final rawBills = json['bills'] as List<dynamic>? ?? [];
    return DueDetailsReport(
      houseHoldId: json['houseHoldId'] as String? ?? '',
      consumerId: json['consumerId'] as String? ?? '',
      // NOTE: API key is lowercase "consumername" here, unlike
      // "consumerName" elsewhere — kept as-is to match exactly.
      consumerName: json['consumername'] as String? ?? '',
      waterMeterNumber: json['waterMeterNumber'] as String? ?? '',
      totalOutstanding: (json['totalOutstanding'] as num?) ?? 0,
      outstandingCount: json['outstandingCount'] as int? ?? 0,
      bills: rawBills
          .whereType<Map<String, dynamic>>()
          .map(DueBill.fromJson)
          .toList(),
    );
  }

  final String houseHoldId;
  final String consumerId;
  final String consumerName;
  final String waterMeterNumber;
  final num totalOutstanding;
  final int outstandingCount;
  final List<DueBill> bills;
}
