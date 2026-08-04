// lib/app/comitee/features/finance/data/water_income_model.dart

class WaterIncomeModel {
  const WaterIncomeModel({
    required this.id,
    required this.voucherNo,
    required this.incomeDate, // raw BS string, e.g. "2083-02-15"
    required this.sourceId,
    required this.amount,
    required this.paymentMethod,
    required this.consumerName,
    required this.consumption,
    required this.description,
  });

  factory WaterIncomeModel.fromJson(Map<String, dynamic> json) {
    return WaterIncomeModel(
      id: json['id'] as String,
      voucherNo: json['voucherNo'] as String,
      incomeDate: json['incomeDate'] as String,
      // NOTE: sample response showed "Meter Installation Fee" here, which
      // looks like a Swagger placeholder rather than a real GUID — every
      // other *Id field in this API (houseHoldId, waterBillingId, role Id)
      // is a GUID. Confirm against a real request before relying on this
      // being either a GUID or a display label.
      sourceId: json['waterincomeSourceId'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['paymentMethods'] as int,
      consumerName: json['consumerName'] as String,
      consumption: (json['consumption'] as num).toDouble(),
      description: json['description'] as String? ?? '',
    );
  }

  final String id;
  final String voucherNo;
  final String incomeDate;
  final String sourceId;
  final double amount;
  final int paymentMethod;
  final String consumerName;
  final double consumption;
  final String description;
}
