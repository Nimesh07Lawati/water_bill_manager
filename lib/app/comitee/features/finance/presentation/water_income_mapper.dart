import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';

extension WaterIncomeMapper on WaterIncomeItem {
  FinanceEntry toFinanceEntry() {
    final parsedDate = DateTime.tryParse(incomeDate);

    return FinanceEntry(
      id: id,
      title: description.isNotEmpty ? description : waterIncomeSourceName,
      category: waterIncomeSourceName,
      amount: amount,
      date: parsedDate ?? DateTime(1970),
      type: TransactionType.income,
      note: voucherNo.isNotEmpty ? 'Voucher: $voucherNo' : null,
      unparseableRawDate: parsedDate == null ? incomeDate : null,
    );
  }
}
