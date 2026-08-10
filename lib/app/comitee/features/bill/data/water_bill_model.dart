// lib/features/finance/model/water_billing_model.dart

enum BillStatus {
  unpaid(0),
  paid(1),
  overdue(2);

  const BillStatus(this.value);
  final int value;

  static BillStatus fromInt(int value) => BillStatus.values.firstWhere(
    (s) => s.value == value,
    orElse: () => BillStatus.unpaid,
  );
}

class WaterBillingModel {
  const WaterBillingModel({
    required this.id,
    required this.billNumber,
    required this.houseHoldId,
    required this.consumerName,
    required this.meterReadingId,
    required this.billingRuleId,
    required this.effectiveFrom,
    required this.effectiveTo,
    required this.billDate,
    required this.previousReading,
    required this.currentReading,
    required this.consumption,
    required this.penaltyAmount,
    required this.discountAmount,
    required this.dueAmount,
    required this.billStatus,
  });

  factory WaterBillingModel.fromJson(Map<String, dynamic> json) {
    return WaterBillingModel(
      id: json['id'] as String? ?? '',
      billNumber: json['billNumber'] as String? ?? '',
      houseHoldId: json['houseHoldId'] as String? ?? '',
      consumerName: json['consumerName'] as String? ?? '',
      meterReadingId: json['meterReadingId'] as String? ?? '',
      billingRuleId: json['billingRuleId'] as String? ?? '',
      // NOTE: effectiveFrom/effectiveTo/billDate are BS (Bikram Sambat)
      // date strings, not valid Gregorian dates — DateTime.parse will
      // throw on these (e.g. "208310-12"). Kept as raw strings until
      // there's a BS date parser/formatter to plug in.
      effectiveFrom: json['effectiveFrom'] as String? ?? '',
      effectiveTo: json['effectiveTo'] as String? ?? '',
      billDate: json['billDate'] as String? ?? '',
      previousReading: (json['previousReading'] as num?)?.toDouble() ?? 0,
      currentReading: (json['currentReading'] as num?)?.toDouble() ?? 0,
      consumption: (json['consumption'] as num?)?.toDouble() ?? 0,
      // NOTE: the FilterWaterBilling list endpoint doesn't return these
      // three fields at all (confirmed from the raw response) — they
      // default to 0 here rather than throwing. If a due amount is
      // needed on this list screen, that likely has to come from a
      // different endpoint (e.g. the due reports API) rather than this
      // one, since it's simply not part of this payload.
      penaltyAmount: (json['penaltyAmount'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
      dueAmount: (json['dueAmount'] as num?)?.toDouble() ?? 0,
      billStatus: BillStatus.fromInt(json['billStatus'] as int? ?? 0),
    );
  }

  final String id;
  final String billNumber;
  final String houseHoldId;
  final String consumerName;
  final String meterReadingId;
  final String billingRuleId;
  final String effectiveFrom;
  final String effectiveTo;
  final String billDate;
  final double previousReading;
  final double currentReading;
  final double consumption;
  final double penaltyAmount;
  final double discountAmount;
  final double dueAmount;
  final BillStatus billStatus;
}
