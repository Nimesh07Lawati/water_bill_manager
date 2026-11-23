import 'package:water_bill_manager/app/app_core/utility/geo_coordinates.dart';
import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

/// Rectangular extent of a place. Kept as a plain pair rather than
/// flutter_map's `LatLngBounds` so this service stays independent of the
/// map widget layer; the caller converts it when framing the camera.
class PlaceBounds {
  const PlaceBounds({required this.southWest, required this.northEast});

  final LatLng southWest;
  final LatLng northEast;
}

/// A single place returned by a geocoding search.
class PlaceResult {
  const PlaceResult({
    required this.name,
    required this.address,
    required this.point,
    this.bounds,
  });

  /// Short label, e.g. "Bhaktapur Durbar Square".
  final String name;

  /// Full human-readable address, minus the [name] prefix.
  final String address;

  final LatLng point;

  /// Extent of the place, when the provider reports one. Used to frame the
  /// camera on areas (a whole ward) instead of zooming to a single point.
  final PlaceBounds? bounds;
}

/// Place search backed by Nominatim, the OpenStreetMap geocoder. Free and
/// key-less, matching the OSM tiles the map already uses.
///
/// Nominatim's usage policy caps this at ~1 request/second and requires a
/// real User-Agent, so callers must debounce
/// (https://operations.osmfoundation.org/policies/nominatim/). For heavy
/// production use, swap in a dedicated geocoder (MapTiler, Photon, …) —
/// only [search] would need to change.
class GeocodingService {
  GeocodingService({Dio? dio})
    : _dio =
          dio ??
          // Deliberately NOT the app's authenticated Dio: that one attaches
          // the bearer token to every request, which must never be sent to
          // a third-party host.
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {
                // Nominatim blocks requests with a missing or generic
                // User-Agent. Must identify the real application.
                'User-Agent': 'com.example.water_bill_manager',
              },
            ),
          );

  final Dio _dio;

  static const _endpoint = 'https://nominatim.openstreetmap.org/search';

  /// Searches for [query]. [near] biases (but does not restrict) results
  /// toward the area the user is currently looking at.
  ///
  /// Throws [DioException] on network failure; a cancelled request
  /// propagates as `DioExceptionType.cancel` and should be ignored by the
  /// caller.
  Future<List<PlaceResult>> search(
    String query, {
    LatLng? near,
    CancelToken? cancelToken,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final response = await _dio.get<dynamic>(
      _endpoint,
      cancelToken: cancelToken,
      queryParameters: {
        'q': trimmed,
        'format': 'jsonv2',
        'limit': 6,
        'addressdetails': 0,
        if (near != null) ...{
          // left,top,right,bottom — a ~110km box around the viewport.
          'viewbox':
              '${near.longitude - 0.5},${near.latitude + 0.5},'
              '${near.longitude + 0.5},${near.latitude - 0.5}',
          // Prefer results in the box, but still return distant matches.
          'bounded': 0,
        },
      },
    );

    final data = response.data;
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(_toPlace)
        .whereType<PlaceResult>()
        .toList();
  }

  static PlaceResult? _toPlace(Map<String, dynamic> json) {
    // Nominatim returns coordinates as strings.
    final lat = double.tryParse('${json['lat']}');
    final lon = double.tryParse('${json['lon']}');
    if (lat == null || lon == null) return null;

    final displayName = json['display_name'] as String? ?? '';
    final parts = displayName
        .split(',')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    final rawName = (json['name'] as String? ?? '').trim();
    final name = rawName.isNotEmpty
        ? rawName
        : (parts.isNotEmpty ? parts.first : displayName);

    // Drop the leading segment when it just repeats the name, so the
    // subtitle adds information instead of echoing the title.
    final addressParts = (parts.isNotEmpty && parts.first == name)
        ? parts.sublist(1)
        : parts;

    return PlaceResult(
      name: name,
      address: addressParts.join(', '),
      point: LatLng(lat, lon),
      bounds: _toBounds(json['boundingbox']),
    );
  }

  /// `boundingbox` arrives as [south, north, west, east], all strings.
  static PlaceBounds? _toBounds(dynamic raw) {
    if (raw is! List || raw.length < 4) return null;
    final values = raw.map((v) => double.tryParse('$v')).toList();
    if (values.any((v) => v == null)) return null;

    final south = values[0]!;
    final north = values[1]!;
    final west = values[2]!;
    final east = values[3]!;

    // A zero-area box has nothing to fit — let the caller fall back to
    // centring on the point.
    if (south == north && west == east) return null;

    // Nominatim is well behaved, but the caller feeds this straight into
    // LatLngBounds, which asserts rather than degrades. A box that cannot be
    // built is reported as "no box" so the caller centres on the point.
    final southWest = toLatLng(south, west);
    final northEast = toLatLng(north, east);
    if (southWest == null || northEast == null) return null;
    if (southWest.latitude > northEast.latitude) return null;
    if (southWest.longitude > northEast.longitude) return null;

    return PlaceBounds(southWest: southWest, northEast: northEast);
  }
}
