// lib/app/comitee/features/finance/data/add_water_expense_model.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';

class AddWaterExpenseRequest {
  const AddWaterExpenseRequest({
    required this.expensesDate,
    required this.expenseCategoryId,
    required this.amount,
    required this.paymentMethod,
    required this.vendorName,
    this.description,
  });

  final DateTime expensesDate;
  final String expenseCategoryId;
  final double amount;
  final PaymentMethod paymentMethod;
  final String vendorName;
  final String? description;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'expensesDate':
        '${expensesDate.year.toString().padLeft(4, '0')}-'
        '${expensesDate.month.toString().padLeft(2, '0')}-'
        '${expensesDate.day.toString().padLeft(2, '0')}',
    'expenseCategoryId': expenseCategoryId,
    'amount': amount,
    'paymentMethods': paymentMethod.value,
    'venderName': vendorName, // API spelling — matches the read model
    if (description != null && description!.isNotEmpty)
      'descriptions': description,
  };
}
