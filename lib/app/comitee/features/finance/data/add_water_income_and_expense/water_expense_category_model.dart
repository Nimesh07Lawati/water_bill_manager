// lib/app/comitee/features/finance/data/water_expense_category_model.dart

class WaterExpenseCategoryModel {
  const WaterExpenseCategoryModel({required this.id, required this.name});

  factory WaterExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return WaterExpenseCategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  final String id;
  final String name;
}
