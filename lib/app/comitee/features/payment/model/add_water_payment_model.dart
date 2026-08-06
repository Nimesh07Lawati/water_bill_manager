// lib/app/comitee/features/payment/model/add_water_payment_model.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';

class AddWaterPaymentRequest {
  const AddWaterPaymentRequest({
    this.expensesId = '',
    required this.houseHoldId,
    required this.paymentDate,
    required this.paidAmount,
    required this.paymentMethod,
  });

  /// Empty string for a new payment — confirm the backend accepts '' on
  /// create rather than expecting this field omitted or a generated GUID.
  final String expensesId;
  final String houseHoldId;
  final DateTime paymentDate;
  final double paidAmount;
  final PaymentMethod paymentMethod;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'expensesId': expensesId,
    'houseHoldId': houseHoldId,
    'paymentDate':
        '${paymentDate.year.toString().padLeft(4, '0')}-'
        '${paymentDate.month.toString().padLeft(2, '0')}-'
        '${paymentDate.day.toString().padLeft(2, '0')}',
    'paidAmount': paidAmount,
    'paymentMethods': paymentMethod.value,
  };
}
