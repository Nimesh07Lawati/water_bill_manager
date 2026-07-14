/// Request payload for adding a new household/consumer.
class AddHouseholdRequest {
  AddHouseholdRequest({
    required this.consumerName,
    required this.familyMember,
    required this.contactNumber,
    required this.email,
    required this.provinceId,
    required this.districtId,
    required this.municipalityId,
    required this.vdcId,
    required this.wardNumber,
    required this.tole,
    required this.registrationDate,
  });

  final String consumerName;
  final int familyMember;
  final String contactNumber;
  final String email;
  final int provinceId;
  final int districtId;
  final int municipalityId;
  final int vdcId;
  final int wardNumber;
  final String tole;
  final String registrationDate; // BS date, e.g. "2083.07.08"

  Map<String, dynamic> toJson() => <String, dynamic>{
    'consumerName': consumerName,
    'familyMember': familyMember,
    'contactNumber': contactNumber,
    'email': email,
    'provinceId': provinceId,
    'districtId': districtId,
    'municipalityId': municipalityId,
    'vdcId': vdcId,
    'wardnumber': wardNumber,
    'tole': tole,
    'registrationDate': registrationDate,
  };

  /// Useful if you need to pre-fill a form for editing before submit,
  /// or reconstruct the request from local state.
  factory AddHouseholdRequest.fromJson(Map<String, dynamic> json) {
    return AddHouseholdRequest(
      consumerName: json['consumerName'] as String? ?? '',
      familyMember: json['familyMember'] as int? ?? 0,
      contactNumber: json['contactNumber'] as String? ?? '',
      email: json['email'] as String? ?? '',
      provinceId: json['provinceId'] as int? ?? 0,
      districtId: json['districtId'] as int? ?? 0,
      municipalityId: json['municipalityId'] as int? ?? 0,
      vdcId: json['vdcId'] as int? ?? 0,
      wardNumber: json['wardnumber'] as int? ?? 0,
      tole: json['tole'] as String? ?? '',
      registrationDate: json['registrationDate'] as String? ?? '',
    );
  }

  /// Handy for form-based flows where you build up the request field by
  /// field and want to update one value immutably.
  AddHouseholdRequest copyWith({
    String? consumerName,
    int? familyMember,
    String? contactNumber,
    String? email,
    int? provinceId,
    int? districtId,
    int? municipalityId,
    int? vdcId,
    int? wardNumber,
    String? tole,
    String? registrationDate,
  }) {
    return AddHouseholdRequest(
      consumerName: consumerName ?? this.consumerName,
      familyMember: familyMember ?? this.familyMember,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      provinceId: provinceId ?? this.provinceId,
      districtId: districtId ?? this.districtId,
      municipalityId: municipalityId ?? this.municipalityId,
      vdcId: vdcId ?? this.vdcId,
      wardNumber: wardNumber ?? this.wardNumber,
      tole: tole ?? this.tole,
      registrationDate: registrationDate ?? this.registrationDate,
    );
  }
}
