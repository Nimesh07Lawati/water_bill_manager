// lib/app/comitee/features/finance/presentation/water_income_mapper.dart

import 'package:water_bill_manager/app/app_core/utility/date_normalizer.dart';

import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';

extension WaterIncomeMapper on WaterIncomeModel {
  FinanceEntry toFinanceEntry() {
    final parsed = DateNormalizer.normalizeToBs(incomeDate);

    return FinanceEntry(
      id: id,
      title: consumerName.isNotEmpty ? '$consumerName · $voucherNo' : voucherNo,
      category: sourceId,
      amount: amount,
      date: _safeParseDate(incomeDate),
      type: TransactionType.income,
      note: description.isEmpty ? null : description,
      unparseableRawDate: parsed == null ? incomeDate : null,
    );
  }
}

DateTime _safeParseDate(String raw) {
  try {
    final bs = DateNormalizer.normalizeToBs(raw);
    if (bs == null) {
      return DateTime(1970); // unparseable / placeholder data (e.g. "string")
    }
    return bs.toDateTime();
  } catch (_) {
    // Belt-and-suspenders — normalizeToBs already returns null on
    // failure, but guard against any unexpected throw too (e.g. from
    // toDateTime() itself) so one bad record never crashes the list.
    return DateTime(1970);
  }
}
