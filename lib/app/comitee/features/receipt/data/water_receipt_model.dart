// lib/features/finance/model/water_receipt_model.dart

import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';

class WaterReceiptModel {
  const WaterReceiptModel({
    required this.id,
    required this.receiptNo,
    required this.waterBillingId,
    required this.billStatus,
    required this.receiptDate,
    required this.paymentMethod,
  });

  factory WaterReceiptModel.fromJson(Map<String, dynamic> json) {
    return WaterReceiptModel(
      id: json['id'] as String,
      receiptNo: json['receiptNo'] as String,
      waterBillingId: json['waterBillingId'] as String,
      billStatus: BillStatus.fromInt(json['billStatus'] as int),
      // BS date string — see note in water_billing_model.dart, not
      // parsed as DateTime for the same reason.
      receiptDate: json['receiptDate'] as String,
      // Raw int for now — map to a PaymentMethod enum once the
      // backend's value meanings (0, 1, 2...) are confirmed.
      paymentMethod: json['paymentMethods'] as int,
    );
  }

  final String id;
  final String receiptNo;
  final String waterBillingId;
  final BillStatus billStatus;
  final String receiptDate;
  final int paymentMethod;
}
