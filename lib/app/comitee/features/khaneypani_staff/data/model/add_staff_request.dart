class AddStaffRequest {
  final String employeeCode;
  final String fullName;
  final int gender;
  final String dob;
  final String contactNumber;
  final String email;
  final String nid;
  final String address;
  final String joiningDate;

  const AddStaffRequest({
    required this.employeeCode,
    required this.fullName,
    required this.gender,
    required this.dob,
    required this.contactNumber,
    required this.email,
    required this.nid,
    required this.address,
    required this.joiningDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'employeeCode': employeeCode,
      'fullName': fullName,
      'gender': gender,
      'dob': dob,
      'contactNumber': contactNumber,
      'email': email,
      'nid': nid,
      'address': address,
      'joiningDate': joiningDate,
    };
  }
}
