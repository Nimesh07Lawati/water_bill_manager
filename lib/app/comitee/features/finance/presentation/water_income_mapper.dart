// lib/app/comitee/features/finance/data/water_income_mapper.dart

import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';

// water_income_mapper.dart
extension WaterIncomeMapper on WaterIncomeModel {
  FinanceEntry toFinanceEntry() {
    return FinanceEntry(
      id: id,
      title: consumerName.isNotEmpty ? '$consumerName · $voucherNo' : voucherNo,
      category: sourceId,
      amount: amount,
      date: _parseBsDate(incomeDate),
      type: TransactionType.income,
      note: description.isEmpty ? null : description,
    );
  }
}

DateTime _parseBsDate(String raw) {
  try {
    return NepaliDateTime.parse(raw).toDateTime();
  } catch (_) {
    // Bad/placeholder data from the backend (e.g. literal "string").
    // Fall back to epoch so this record doesn't crash the whole list —
    // it'll just sort to the very bottom and be visually obvious as bad data.
    return DateTime(1970);
  }
}
