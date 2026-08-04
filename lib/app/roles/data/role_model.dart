// lib/app/comitee/features/roles/data/role_model.dart

class RoleModel {
  const RoleModel({required this.id, required this.name});

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(id: json['Id'] as String, name: json['Name'] as String);
  }

  final String id;
  final String name;
}
