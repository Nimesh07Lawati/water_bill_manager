// lib/app/employee/data/model/add_water_receipt_model.dart

enum PaymentMethod {
  cash(1),
  creditCard(2),
  debitCard(3),
  bankTransfer(4),
  mobilePayment(5),
  cheque(6);

  const PaymentMethod(this.value);
  final int value;

  static PaymentMethod fromInt(int value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.value == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}

class AddWaterReceiptRequest {
  const AddWaterReceiptRequest({
    required this.waterBillingId,
    required this.receiptDate,
    required this.paymentMethod,
  });

  final String waterBillingId;
  final DateTime receiptDate;
  final PaymentMethod paymentMethod;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'waterBillingId': waterBillingId,
    // yyyy-MM-dd — same assumption as AddWaterPaymentRequest; confirm
    // against a real accepted request.
    'receiptDate':
        '${receiptDate.year.toString().padLeft(4, '0')}-'
        '${receiptDate.month.toString().padLeft(2, '0')}-'
        '${receiptDate.day.toString().padLeft(2, '0')}',
    'paymentMethods': paymentMethod.value,
  };
}
