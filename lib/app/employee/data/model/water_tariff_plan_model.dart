class WaterTariffPlan {
  const WaterTariffPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.isDefault,
  });

  final String id;
  final String name;
  final String description;
  final bool isDefault;

  factory WaterTariffPlan.fromJson(Map<String, dynamic> json) =>
      WaterTariffPlan(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        isDefault: json['isDefault'] as bool? ?? false,
      );
}
