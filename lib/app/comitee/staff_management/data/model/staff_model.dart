class StaffModel {
  final String id;
  final String employeeCode;
  final String fullName;
  final int gender;
  final String dob;
  final String contactNumber;
  final String email;
  final String nid;
  final String address;
  final String imgUrl;
  final String joiningDate;

  const StaffModel({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.gender,
    required this.dob,
    required this.contactNumber,
    required this.email,
    required this.nid,
    required this.address,
    required this.imgUrl,
    required this.joiningDate,
  });

  /// Convenience getter — adjust the mapping to match your actual
  /// gender enum values (1 = Male here, based on sample data).
  bool get isMale => gender == 1;

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id'] as String? ?? '',
      employeeCode: json['employeeCode'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      gender: json['gender'] as int? ?? 0,
      dob: json['dob'] as String? ?? '',
      contactNumber: json['contactNumber'] as String? ?? '',
      email: json['email'] as String? ?? '',
      nid: json['nid'] as String? ?? '',
      address: json['address'] as String? ?? '',
      imgUrl: json['imgUrl'] as String? ?? '',
      joiningDate: json['joiningDate'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeCode': employeeCode,
      'fullName': fullName,
      'gender': gender,
      'dob': dob,
      'contactNumber': contactNumber,
      'email': email,
      'nid': nid,
      'address': address,
      'imgUrl': imgUrl,
      'joiningDate': joiningDate,
    };
  }

  StaffModel copyWith({
    String? id,
    String? employeeCode,
    String? fullName,
    int? gender,
    String? dob,
    String? contactNumber,
    String? email,
    String? nid,
    String? address,
    String? imgUrl,
    String? joiningDate,
  }) {
    return StaffModel(
      id: id ?? this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      fullName: fullName ?? this.fullName,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      nid: nid ?? this.nid,
      address: address ?? this.address,
      imgUrl: imgUrl ?? this.imgUrl,
      joiningDate: joiningDate ?? this.joiningDate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StaffModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'StaffModel(id: $id, fullName: $fullName)';
}
