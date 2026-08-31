// lib/app/comitee/features/finance/data/add_water_income_model.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';

class AddWaterIncomeRequest {
  const AddWaterIncomeRequest({
    required this.incomeDate,
    required this.waterIncomeSourceId,
    required this.waterIncomeSourceName,
    required this.amount,
    required this.paymentMethod,
    this.waterPaymentId,
    this.waterBillingId,
    this.description,
  });

  final DateTime incomeDate;
  final String waterIncomeSourceId;

  /// Stored alongside the id because Firestore cannot join the source
  /// catalogue at read time the way the old REST backend did. Keeping the
  /// name on the record also makes it self-describing: renaming a source
  /// later must not silently rewrite what past entries were filed under.
  final String waterIncomeSourceName;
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
    // Key casing must match WaterIncomeItem.fromJson exactly — Firestore
    // returns what was written, with no server-side normalisation.
    'waterincomeSourceId': waterIncomeSourceId,
    'waterincomeSourceName': waterIncomeSourceName,
    'amount': amount,
    'paymentMethods': paymentMethod.value,
    if (waterPaymentId != null) 'waterPaymentId': waterPaymentId,
    if (waterBillingId != null) 'waterBillingId': waterBillingId,
    if (description != null && description!.isNotEmpty)
      'description': description,
  };
}
