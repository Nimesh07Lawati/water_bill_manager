import 'package:water_bill_manager/app/app_core/utility/date_normalizer.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';

extension WaterIncomeMapper on WaterIncomeItem {
  FinanceEntry toFinanceEntry() {
    final bs = DateNormalizer.normalizeToBs(incomeDate);
    final parsedDate = _safeParseDate(incomeDate);

    return FinanceEntry(
      id: id,
      title: description.isNotEmpty ? description : waterIncomeSourceName,
      category: waterIncomeSourceName,
      amount: amount,
      date: parsedDate,
      type: TransactionType.income,
      note: voucherNo.isNotEmpty ? 'Voucher: $voucherNo' : null,
      unparseableRawDate: bs == null ? incomeDate : null,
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
