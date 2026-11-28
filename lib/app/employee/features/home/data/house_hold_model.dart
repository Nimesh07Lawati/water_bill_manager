import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/utility/geo_coordinates.dart';

/// Top-level API response wrapper for the household/consumer list endpoint.
class HouseholdListResponse {
  HouseholdListResponse({
    required this.data,
    required this.message,
    required this.statusCode,
  });

  factory HouseholdListResponse.fromJson(Map<String, dynamic> json) {
    return HouseholdListResponse(
      data: HouseholdData.fromJson(
        json['Data'] as Map<String, dynamic>? ?? const <String, dynamic>{},
      ),
      message: json['Message'] as String? ?? '',
      statusCode: json['StatusCode'] as int? ?? 0,
    );
  }

  final HouseholdData data;
  final String message;
  final int statusCode;

  bool get isSuccess => statusCode == 200;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'Data': data.toJson(),
    'Message': message,
    'StatusCode': statusCode,
  };
}

/// Paginated container for household/consumer items.
class HouseholdData {
  HouseholdData({
    required this.items,
    required this.totalItems,
    required this.pageIndex,
    required this.pageSize,
    required this.totalPages,
    required this.firstPage,
    required this.lastPage,
    this.previousPage,
    this.nextPage,
  });

  factory HouseholdData.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems =
        json['Items'] as List<dynamic>? ?? <dynamic>[];
    return HouseholdData(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(HouseholdItem.fromJson)
          .toList(),
      totalItems: json['TotalItems'] as int? ?? 0,
      pageIndex: json['PageIndex'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 0,
      totalPages: json['TotalPages'] as int? ?? 1,
      firstPage: json['FirstPage'] as int? ?? 1,
      lastPage: json['LastPage'] as int? ?? 1,
      previousPage: json['PreviousPage'] as int?,
      nextPage: json['NextPage'] as int?,
    );
  }

  final List<HouseholdItem> items;
  final int totalItems;
  final int pageIndex;
  final int pageSize;
  final int totalPages;
  final int firstPage;
  final int lastPage;
  final int? previousPage;
  final int? nextPage;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'Items': items.map((HouseholdItem i) => i.toJson()).toList(),
    'TotalItems': totalItems,
    'PageIndex': pageIndex,
    'pageSize': pageSize,
    'TotalPages': totalPages,
    'FirstPage': firstPage,
    'LastPage': lastPage,
    'PreviousPage': previousPage,
    'NextPage': nextPage,
  };
}

/// A single household/consumer record.
class HouseholdItem {
  HouseholdItem({
    required this.id,
    required this.consumerId,
    required this.consumerName,
    required this.meterNumber,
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
    required this.latitude,
    required this.longitude,
    required this.qrCode,
  });

  factory HouseholdItem.fromJson(Map<String, dynamic> json) {
    return HouseholdItem(
      id: json['id'] as String? ?? '',
      consumerId: json['consumerId'] as String? ?? '',
      consumerName: json['consumerName'] as String? ?? '',
      meterNumber: json['meterNumber'] as String? ?? '',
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
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      qrCode: json['qrCode'] as String? ?? '',
    );
  }

  final String id;
  final String consumerId;
  final String consumerName;
  final String meterNumber;
  final int familyMember;
  final String contactNumber;
  final String email;
  final int provinceId;
  final int districtId;
  final int municipalityId;
  final int vdcId;
  final int wardNumber;
  final String tole;
  final String registrationDate; // e.g. "2083.07.08" — BS date, kept as string
  final double latitude;
  final double longitude;
  final String qrCode; // relative path, e.g. "/khaneypani/<uuid>.png"

  /// Where the house is, or null when the record carries no usable
  /// coordinates.
  ///
  /// Goes through [toLatLng] rather than building a [LatLng] directly: the
  /// raw longitude is not trustworthy. A household saved from the map picker
  /// can carry an unwrapped value like 378.0521, which latlong2 happily
  /// stores and `LatLngBounds` then throws on.
  LatLng? get location => toLatLng(latitude, longitude);

  /// Whether this item has usable geo-coordinates for map display.
  bool get hasLocation => location != null;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'consumerId': consumerId,
    'consumerName': consumerName,
    'meterNumber': meterNumber,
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
    'latitude': latitude,
    'longitude': longitude,
    'qrCode': qrCode,
  };

  // Identity by id, matching StaffModel. A select field compares its current
  // value against the items it was given; those come from a separate fetch,
  // so without this a household picked from one list would not match the
  // same household in another and the field would fall back to its hint.
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is HouseholdItem && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
