/// Body for `PATCH KhaneyPaniHouseHolds/UpdateHousehold/{id}`.
///
/// Deliberately not [AddHouseholdRequest] with a different endpoint: the
/// server spells the tariff plan key **`waterTrrifPlanId`** here — missing an
/// 'a' — while AddHouseHolds takes `waterTariffPlanId`. Reusing the add model
/// would post a key the update endpoint ignores, and the household's tariff
/// plan would silently never change.
///
/// Despite the PATCH verb the schema carries every field, so this is a full
/// replacement: anything left out is anything you are prepared to overwrite.
class UpdateHouseholdRequest {
  const UpdateHouseholdRequest({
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
    required this.waterTariffPlanId,
    required this.waterRateSlabId,
    required this.latitude,
    required this.longitude,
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
  final String registrationDate;

  /// Held under the correct spelling in Dart; only [toJson] uses the
  /// server's misspelling, so the typo stops at the wire.
  final String waterTariffPlanId;
  final String waterRateSlabId;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'consumerName': consumerName,
    'familyMember': familyMember,
    'contactNumber': contactNumber,
    'email': email,
    'provinceId': provinceId,
    'districtId': districtId,
    'municipalityId': municipalityId,
    'vdcId': vdcId,
    // Lowercase 'n', matching AddHouseHolds and the update schema.
    'wardnumber': wardNumber,
    'tole': tole,
    'registrationDate': registrationDate,
    // The server's spelling. See the class doc.
    'waterTrrifPlanId': waterTariffPlanId,
    'waterRateSlabId': waterRateSlabId,
    'latitude': latitude,
    'longitude': longitude,
  };
}
