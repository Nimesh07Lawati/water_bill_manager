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
      id: json['id'] as String,
      billNumber: json['billNumber'] as String,
      houseHoldId: json['houseHoldId'] as String,
      consumerName: json['consumerName'] as String,
      meterReadingId: json['meterReadingId'] as String,
      billingRuleId: json['billingRuleId'] as String,
      // NOTE: effectiveFrom/effectiveTo/billDate are BS (Bikram Sambat)
      // date strings, not valid Gregorian dates — DateTime.parse will
      // throw on these (e.g. "208310-12"). Kept as raw strings until
      // there's a BS date parser/formatter to plug in.
      effectiveFrom: json['effectiveFrom'] as String,
      effectiveTo: json['effectiveTo'] as String,
      billDate: json['billDate'] as String,
      previousReading: (json['previousReading'] as num).toDouble(),
      currentReading: (json['currentReading'] as num).toDouble(),
      consumption: (json['consumption'] as num).toDouble(),
      penaltyAmount: (json['penaltyAmount'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num).toDouble(),
      dueAmount: (json['dueAmount'] as num).toDouble(),
      billStatus: BillStatus.fromInt(json['billStatus'] as int),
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
