// lib/app/comitee/features/finance/data/add_water_income_model.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';

class AddWaterIncomeRequest {
  const AddWaterIncomeRequest({
    required this.incomeDate,
    required this.waterIncomeSourceId,
    required this.amount,
    required this.paymentMethod,
    this.waterPaymentId,
    this.waterBillingId,
    this.description,
  });

  final DateTime incomeDate;
  final String waterIncomeSourceId;
  final double amount;
  final PaymentMethod paymentMethod;
  final String? waterPaymentId;
  final String? waterBillingId;
  final String? description;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'incomeDate':
        '${incomeDate.year.toString().padLeft(4, '0')}-'
        '${incomeDate.month.toString().padLeft(2, '0')}-'
        '${incomeDate.day.toString().padLeft(2, '0')}',
    'waterincomeSourceId': waterIncomeSourceId,
    'amount': amount,
    'paymentMethods': paymentMethod.value,
    if (waterPaymentId != null) 'waterPaymentId': waterPaymentId,
    if (waterBillingId != null) 'waterBillingId': waterBillingId,
    if (description != null && description!.isNotEmpty)
      'description': description,
  };
}
