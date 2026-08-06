// lib/app/comitee/features/finance/data/water_expense_mapper.dart

import 'package:water_bill_manager/app/app_core/utility/date_normalizer.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_model.dart';

extension WaterExpenseMapper on WaterExpenseModel {
  FinanceEntry toFinanceEntry() {
    final parsed = DateNormalizer.normalizeToBs(expensesDate);
    return FinanceEntry(
      id: id,
      title: vendorName.isNotEmpty ? '$vendorName · $expensesNo' : expensesNo,
      category: category,
      amount: amount,
      date: _safeParseDate(expensesDate),
      type: TransactionType.expense,
      note: description.isEmpty ? null : description,
      unparseableRawDate: parsed == null ? expensesDate : null,
    );
  }
}

DateTime _safeParseDate(String raw) {
  try {
    final bs = DateNormalizer.normalizeToBs(raw);
    if (bs == null) return DateTime(1970);
    return bs.toDateTime();
  } catch (_) {
    return DateTime(1970);
  }
}
