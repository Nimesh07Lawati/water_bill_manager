// lib/app/comitee/features/receipt/data/add_water_receipt_model.dart

import '../../../../app_core/constants/enums/bill_status.dart';

class AddWaterReceiptRequest {
  const AddWaterReceiptRequest({required this.waterPaymentId});

  final String waterPaymentId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'waterPaymentId': waterPaymentId,
  };
}

/// Full receipt detail returned by AddWaterReceipt — used to render the
/// print/receipt PDF. Field names match the API's PascalCase response.
class WaterReceiptDetailModel {
  const WaterReceiptDetailModel({
    required this.id,
    required this.billNumber,
    required this.householdId,
    required this.consumerId,
    required this.consumerName,
    required this.address,
    required this.contactNumber,
    required this.billDate,
    required this.previousReading,
    required this.currentReading,
    required this.consumption,
    required this.totalAmount,
    required this.paidAmount,
    required this.outstandingAmount,
    required this.billStatus,
    required this.createdAt,
  });

  factory WaterReceiptDetailModel.fromJson(Map<String, dynamic> json) {
    return WaterReceiptDetailModel(
      id: json['Id'] as String? ?? '',
      billNumber: json['BillNumber'] as String? ?? '',
      householdId: json['HouseholdId'] as String? ?? '',
      consumerId: json['ConsumerId'] as String? ?? '',
      consumerName: json['ConsumerName'] as String? ?? '',
      address: json['Address'] as String? ?? '',
      contactNumber: json['ContactNumber'] as String? ?? '',
      // BS date string — kept raw, same as elsewhere.
      billDate: json['BillDate'] as String? ?? '',
      previousReading: (json['PreviousReading'] as num?)?.toDouble() ?? 0,
      currentReading: (json['CurrentReading'] as num?)?.toDouble() ?? 0,
      consumption: (json['Consumption'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['TotalAmount'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['PaidAmount'] as num?)?.toDouble() ?? 0,
      outstandingAmount: (json['OutstandingAmount'] as num?)?.toDouble() ?? 0,
      billStatus: BillStatus.fromInt(json['BillStatus'] as int? ?? 1),
      // Gregorian ISO timestamp — this one IS safely DateTime-parseable.
      createdAt:
          DateTime.tryParse(json['CreatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String billNumber;
  final String householdId;
  final String consumerId;
  final String consumerName;
  final String address;
  final String contactNumber;
  final String billDate;
  final double previousReading;
  final double currentReading;
  final double consumption;
  final double totalAmount;
  final double paidAmount;
  final double outstandingAmount;
  final BillStatus billStatus;
  final DateTime createdAt;
}
