// lib/app/comitee/features/receipt/data/add_water_receipt_model.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';

class AddWaterReceiptRequest {
  const AddWaterReceiptRequest({
    required this.waterPaymentId,
    required this.receiptDate,
    required this.paidAmount,
    required this.paymentMethod,
  });

  final String waterPaymentId;
  final DateTime receiptDate;
  final double paidAmount;
  final PaymentMethod paymentMethod;

  Map<String, dynamic> toJson() => <String, dynamic>{
    // NOTE: schema key is lowercase "waterpaymentId" (not waterPaymentId) —
    // keep this exact casing on the wire even though the Dart field is
    // camelCase.
    'waterpaymentId': waterPaymentId,
    // yyyy-MM-dd — same assumption as before; confirm against a real
    // accepted request.
    'receiptDate':
        '${receiptDate.year.toString().padLeft(4, '0')}-'
        '${receiptDate.month.toString().padLeft(2, '0')}-'
        '${receiptDate.day.toString().padLeft(2, '0')}',
    'paidAmount': paidAmount,
    'paymentMethods': paymentMethod.value,
  };
}
