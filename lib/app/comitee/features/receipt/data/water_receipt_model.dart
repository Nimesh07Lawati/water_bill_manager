// lib/features/finance/model/water_receipt_model.dart

class WaterReceiptModel {
  const WaterReceiptModel({
    required this.id,
    required this.receiptNo,
    required this.waterPaymentId,
    required this.paymentNumber,
    required this.paidAmount,
    required this.receiptDate,
    required this.paymentMethod,
  });

  factory WaterReceiptModel.fromJson(Map<String, dynamic> json) {
    return WaterReceiptModel(
      id: json['id'] as String? ?? '',
      receiptNo: json['receiptNo'] as String? ?? '',
      // NOTE: capitalized in the response, unlike every other key here —
      // confirm with backend this isn't a typo that'll change later.
      waterPaymentId: json['WaterPaymentId'] as String? ?? '',
      paymentNumber: json['paymentNumber'] as String? ?? '',
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      // BS date string — see note in water_billing_model.dart, not
      // parsed as DateTime for the same reason.
      receiptDate: json['receiptDate'] as String? ?? '',
      // Raw int for now — mapped via PaymentMethod.fromInt() in the UI.
      paymentMethod: json['paymentMethods'] as int? ?? 0,
    );
  }

  final String id;
  final String receiptNo;
  final String waterPaymentId;
  final String paymentNumber;
  final double paidAmount;
  final String receiptDate;
  final int paymentMethod;
}
