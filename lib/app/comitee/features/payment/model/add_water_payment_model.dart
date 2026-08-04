// lib/app/comitee/features/payment/model/add_water_payment_model.dart

class AddWaterPaymentRequest {
  const AddWaterPaymentRequest({
    required this.houseHoldId,
    required this.paymentDate,
    required this.paidAmount,
  });

  final String houseHoldId;
  final DateTime paymentDate;
  final double paidAmount;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'houseHoldId': houseHoldId,
    // yyyy-MM-dd — confirm this matches what the backend expects.
    'paymentDate':
        '${paymentDate.year.toString().padLeft(4, '0')}-'
        '${paymentDate.month.toString().padLeft(2, '0')}-'
        '${paymentDate.day.toString().padLeft(2, '0')}',
    'paidAmount': paidAmount,
  };
}
