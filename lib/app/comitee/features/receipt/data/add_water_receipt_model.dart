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
      id: _str(json, 'id'),
      billNumber: _str(json, 'billNumber'),
      householdId: _str(json, 'householdId'),
      consumerId: _str(json, 'consumerId'),
      consumerName: _str(json, 'consumerName'),
      address: _str(json, 'address'),
      contactNumber: _str(json, 'contactNumber'),
      // BS date string — kept raw, same as elsewhere.
      billDate: _str(json, 'billDate'),
      previousReading: _num(json, 'previousReading'),
      currentReading: _num(json, 'currentReading'),
      consumption: _num(json, 'consumption'),
      totalAmount: _num(json, 'totalAmount'),
      paidAmount: _num(json, 'paidAmount'),
      outstandingAmount: _num(json, 'outstandingAmount'),
      billStatus: BillStatus.fromInt(_read(json, 'billStatus') as int? ?? 1),
      // Gregorian ISO timestamp — this one IS safely DateTime-parseable.
      createdAt: DateTime.tryParse(_str(json, 'createdAt')) ?? DateTime.now(),
    );
  }

  /// Reads [camelKey], falling back to its PascalCase spelling.
  ///
  /// This model used to read PascalCase field names exclusively, which
  /// silently produced a receipt with a blank consumer name and Rs. 0
  /// everywhere — every lookup missed and fell through to its default,
  /// so nothing threw and nothing looked broken until the PDF came out.
  /// Payload fields are camelCase everywhere else in this app (the
  /// PascalCase spellings — Data, Items, TotalItems — belong to the
  /// pagination envelope, not to record fields), so camelCase is tried
  /// first. The fallback stays because this API has already been
  /// inconsistent once: see the stray `WaterPaymentId` in
  /// WaterReceiptModel.fromJson.
  static Object? _read(Map<String, dynamic> json, String camelKey) {
    final value = json[camelKey];
    if (value != null) return value;
    final pascalKey = camelKey[0].toUpperCase() + camelKey.substring(1);
    return json[pascalKey];
  }

  static String _str(Map<String, dynamic> json, String key) =>
      _read(json, key) as String? ?? '';

  static double _num(Map<String, dynamic> json, String key) =>
      (_read(json, key) as num?)?.toDouble() ?? 0;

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
