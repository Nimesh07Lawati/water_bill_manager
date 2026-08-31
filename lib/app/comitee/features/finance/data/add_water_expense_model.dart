// lib/app/comitee/features/finance/data/add_water_expense_model.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';

class AddWaterExpenseRequest {
  const AddWaterExpenseRequest({
    required this.expensesDate,
    required this.expenseCategoryId,
    required this.expenseCategoryName,
    required this.amount,
    required this.paymentMethod,
    required this.vendorName,
    this.description,
  });

  final DateTime expensesDate;
  final String expenseCategoryId;

  /// Stored alongside the id because Firestore cannot join the category
  /// catalogue at read time the way the old REST backend did. Keeping the
  /// name on the record also makes it self-describing: renaming a category
  /// later must not silently rewrite what past entries were filed under.
  final String expenseCategoryName;
  final double amount;
  final PaymentMethod paymentMethod;
  final String vendorName;
  final String? description;

  // Key names must match WaterExpenseModel.fromJson exactly — Firestore
  // returns what was written, with no server-side normalisation.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'expensesDate':
        '${expensesDate.year.toString().padLeft(4, '0')}-'
        '${expensesDate.month.toString().padLeft(2, '0')}-'
        '${expensesDate.day.toString().padLeft(2, '0')}',
    'expenseCategoryId': expenseCategoryId,
    'expensesCategory': expenseCategoryName,
    'amount': amount,
    'paymentMethods': paymentMethod.value,
    'venderName': vendorName, // API spelling — matches the read model
    if (description != null && description!.isNotEmpty)
      'descriptions': description,
  };
}
