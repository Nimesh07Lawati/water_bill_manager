import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';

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
