// lib/app/comitee/features/finance/data/water_expense_model.dart

class WaterExpenseModel {
  const WaterExpenseModel({
    required this.id,
    required this.expensesNo,
    required this.expensesDate, // raw BS string
    required this.category,
    required this.amount,
    required this.paymentMethod,
    required this.vendorName,
    required this.description,
  });

  factory WaterExpenseModel.fromJson(Map<String, dynamic> json) {
    return WaterExpenseModel(
      id: json['id'] as String,
      expensesNo: json['expensesNo'] as String,
      expensesDate: json['expensesDate'] as String,
      category: json['expensesCategory'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['paymentMethods'] as int,
      vendorName:
          json['venderName'] as String? ?? '', // note: API spells it "vender"
      description:
          json['descriptions'] as String? ??
          '', // note: plural, unlike income's "description"
    );
  }

  final String id;
  final String expensesNo;
  final String expensesDate;
  final String category;
  final double amount;
  final int paymentMethod;
  final String vendorName;
  final String description;
}
