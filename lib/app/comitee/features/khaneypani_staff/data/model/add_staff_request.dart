class AddStaffRequest {
  final String username;
  final String password;
  final String fullName;
  final int gender;
  final String dob;
  final String contactNumber;
  final String email;
  final String nid;
  final String address;
  final String joiningDate;
  final List<String> rolesId;

  const AddStaffRequest({
    required this.username,
    required this.password,
    required this.fullName,
    required this.gender,
    required this.dob,
    required this.contactNumber,
    required this.email,
    required this.nid,
    required this.address,
    required this.joiningDate,
    required this.rolesId,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'fullName': fullName,
      'gender': gender,
      'dob': dob,
      'contactNumber': contactNumber,
      'email': email,
      'nid': nid,
      'address': address,
      'joiningDate': joiningDate,
      'rolesId': rolesId,
    };
  }
}
