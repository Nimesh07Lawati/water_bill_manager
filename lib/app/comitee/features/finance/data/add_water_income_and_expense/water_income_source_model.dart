// lib/app/comitee/features/finance/data/water_income_source_model.dart

class WaterIncomeSourceModel {
  const WaterIncomeSourceModel({required this.id, required this.name});

  factory WaterIncomeSourceModel.fromJson(Map<String, dynamic> json) {
    return WaterIncomeSourceModel(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  final String id;
  final String name;
}
