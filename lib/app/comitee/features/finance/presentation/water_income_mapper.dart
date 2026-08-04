// lib/app/comitee/features/finance/data/water_income_mapper.dart

import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/admin_finance_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';

extension WaterIncomeMapper on WaterIncomeModel {
  FinanceEntry toFinanceEntry() {
    return FinanceEntry(
      id: id,
      title: consumerName.isNotEmpty ? '$consumerName · $voucherNo' : voucherNo,
      category: sourceId,
      amount: amount,
      // ASSUMPTION: NepaliDateTime.parse(...).toDateTime() exists on your
      // Nepali date package — verify the exact method name/import against
      // whatever's already used in AddStaffScreen.
      date: NepaliDateTime.parse(incomeDate).toDateTime(),
      type: TransactionType.income,
      note: description.isEmpty ? null : description,
    );
  }
}
