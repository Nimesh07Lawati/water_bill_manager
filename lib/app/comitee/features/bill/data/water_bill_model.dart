// lib/features/finance/model/water_billing_model.dart

import 'package:water_bill_manager/app/app_core/constants/enums/bill_status.dart';

class WaterBillingModel {
  const WaterBillingModel({
    required this.id,
    required this.billNumber,
    required this.houseHoldId,
    required this.consumerName,
    required this.meterReadingId,
    required this.billingRuleId,
    required this.effectiveFrom,
    required this.effectiveTo,
    required this.billDate,
    required this.previousReading,
    required this.currentReading,
    required this.consumption,
    required this.totalAmount,
    required this.outstandingAmount,
    required this.penaltyAmount,
    required this.discountAmount,
    required this.dueAmount,
    required this.billStatus,
  });

  factory WaterBillingModel.fromJson(Map<String, dynamic> json) {
    return WaterBillingModel(
      id: json['id'] as String? ?? '',
      billNumber: json['billNumber'] as String? ?? '',
      houseHoldId: json['houseHoldId'] as String? ?? '',
      consumerName: json['consumerName'] as String? ?? '',
      meterReadingId: json['meterReadingId'] as String? ?? '',
      billingRuleId: json['billingRuleId'] as String? ?? '',
      // NOTE: effectiveFrom/effectiveTo/billDate are BS (Bikram Sambat)
      // date strings, not valid Gregorian dates — DateTime.parse will
      // throw on these (e.g. "208310-12"). Kept as raw strings until
      // there's a BS date parser/formatter to plug in.
      effectiveFrom: json['effectiveFrom'] as String? ?? '',
      effectiveTo: json['effectiveTo'] as String? ?? '',
      billDate: json['billDate'] as String? ?? '',
      previousReading: (json['previousReading'] as num?)?.toDouble() ?? 0,
      currentReading: (json['currentReading'] as num?)?.toDouble() ?? 0,
      consumption: (json['consumption'] as num?)?.toDouble() ?? 0,
      // These two ARE returned by FilterWaterBilling — this is the
      // amount to use for display on this list screen.
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      outstandingAmount: (json['outstandingAmount'] as num?)?.toDouble() ?? 0,
      // NOTE: penaltyAmount/discountAmount/dueAmount are NOT part of
      // the FilterWaterBilling list payload (confirmed from the raw
      // response) — they default to 0 here rather than throwing. If
      // these are needed on this screen, they'll have to come from a
      // different endpoint (e.g. a due-reports/detail API).
      penaltyAmount: (json['penaltyAmount'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
      dueAmount: (json['dueAmount'] as num?)?.toDouble() ?? 0,
      billStatus: BillStatus.fromInt(json['billStatus'] as int? ?? 1),
    );
  }

  final String id;
  final String billNumber;
  final String houseHoldId;
  final String consumerName;
  final String meterReadingId;
  final String billingRuleId;
  final String effectiveFrom;
  final String effectiveTo;
  final String billDate;
  final double previousReading;
  final double currentReading;
  final double consumption;
  final double totalAmount;
  final double outstandingAmount;
  final double penaltyAmount;
  final double discountAmount;
  final double dueAmount;
  final BillStatus billStatus;

  /// What one unit of water worked out to on this bill.
  ///
  /// Derived, not reported: the FilterWaterBilling payload carries a
  /// [billingRuleId] but no rate field, so there is nothing to read the
  /// tariff from here. That makes this an *effective* rate — if the
  /// server folds a penalty, a service charge, or slab tiers into
  /// [totalAmount], it will differ from the headline tariff. Swap this
  /// for the real field the moment the API returns one.
  ///
  /// Null when [consumption] is 0 — no units means nothing to divide by,
  /// and reporting Rs. 0/kL (or a division blow-up) would be worse than
  /// showing nothing.
  double? get effectiveRatePerUnit =>
      consumption > 0 ? totalAmount / consumption : null;
}
