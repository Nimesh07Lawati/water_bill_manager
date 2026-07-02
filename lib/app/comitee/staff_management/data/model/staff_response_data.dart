import 'staff_list_data.dart'; // update path to match your project structure

class StaffResponse {
  final StaffListData data;
  final String message;
  final int statusCode;

  const StaffResponse({
    required this.data,
    required this.message,
    required this.statusCode,
  });

  bool get isSuccess => statusCode == 200;

  factory StaffResponse.fromJson(Map<String, dynamic> json) {
    return StaffResponse(
      data: StaffListData.fromJson(json['Data'] as Map<String, dynamic>),
      message: json['Message'] as String? ?? '',
      statusCode: json['StatusCode'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Data': data.toJson(),
      'Message': message,
      'StatusCode': statusCode,
    };
  }
}
