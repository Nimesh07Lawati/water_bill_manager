// lib/app/comitee/features/payment/data/water_payment_model.dart

import 'package:water_bill_manager/app/app_core/utility/date_normalizer.dart';

class WaterPaymentModel {
  const WaterPaymentModel({
    required this.id,
    required this.paymentNumber,
    required this.houseHoldId,
    required this.consumerName,
    required this.paymentDate,
    required this.paidAmount,
  });

  factory WaterPaymentModel.fromJson(Map<String, dynamic> json) {
    return WaterPaymentModel(
      id: json['id'] as String? ?? '',
      paymentNumber: json['paymentNumber'] as String? ?? '',
      houseHoldId: json['houseHoldId'] as String? ?? '',
      consumerName: json['consumerName'] as String? ?? '',
      // BS date string — same as billing/receipt dates, kept raw.
      paymentDate: json['paymentDate'] as String? ?? '',
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
    );
  }

  final String id;
  final String paymentNumber;
  final String houseHoldId;
  final String consumerName;
  final String paymentDate;
  final double paidAmount;

  /// [paymentDate] in BS.
  ///
  /// FilterWaterPayment returns a Gregorian date — "2026-09-01" — while the
  /// billing endpoints return BS. Left unconverted, the payments list reads in
  /// a different calendar from every other date in the app.
  ///
  /// Falls back to the raw string rather than inventing one: this field has
  /// been seen carrying placeholder text from seed data.
  String get paymentDateBs =>
      DateNormalizer.normalizeToBsString(paymentDate, fallback: paymentDate);
}
