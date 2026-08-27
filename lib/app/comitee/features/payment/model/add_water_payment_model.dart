// lib/app/comitee/features/payment/model/add_water_payment_model.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';

class AddWaterPaymentRequest {
  const AddWaterPaymentRequest({
    required this.houseHoldId,
    required this.consumerName,
    required this.paymentDate,
    required this.paidAmount,
    required this.paymentMethod,
  });

  final String houseHoldId;
  final String consumerName;
  final DateTime paymentDate;
  final double paidAmount;
  final PaymentMethod paymentMethod;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'houseHoldId': houseHoldId,
    'consumerName': consumerName,
    'paymentNumber': 'PMT-${DateTime.now().millisecondsSinceEpoch}',
    'paymentDate':
        '${paymentDate.year.toString().padLeft(4, '0')}-'
        '${paymentDate.month.toString().padLeft(2, '0')}-'
        '${paymentDate.day.toString().padLeft(2, '0')}',
    'paidAmount': paidAmount,
    'paymentMethods': paymentMethod.value,
  };
}
