// lib/app/app_core/utility/geo_coordinates.dart

import 'package:latlong2/latlong.dart';

/// Brings a longitude back into [-180, 180].
///
/// Longitude is cyclical, so a value outside that range is not nonsense — it
/// is the same meridian wound another turn around the globe. flutter_map
/// reports *unwrapped* longitudes once the user pans past the antimeridian,
/// so a household saved from the location picker can carry 378.0521, which
/// names exactly the same place as 18.0521.
///
/// Nothing catches this on its own: latlong2's [LatLng] stores whatever it is
/// handed and only offers an `isValid` getter, so the first thing to object is
/// `LatLngBounds`, which asserts — and took the map view down on open.
double normalizeLongitude(double longitude) {
  if (longitude >= -180 && longitude <= 180) return longitude;
  // Dart's `%` with a positive divisor already returns a non-negative result,
  // so this lands in [0, 360) before being shifted back down.
  return ((longitude + 180) % 360) - 180;
}

/// The pair as a point on the map, or null when it cannot name one.
///
/// Latitude is *not* cyclical — past the poles there is nowhere to wrap to —
/// so an out-of-range value disqualifies the record instead of being folded.
/// (0, 0) is the API's "no location set" sentinel, a thousand kilometres off
/// the coast of Ghana.
LatLng? toLatLng(double latitude, double longitude) {
  if (latitude.isNaN || longitude.isNaN) return null;
  if (latitude.isInfinite || longitude.isInfinite) return null;
  if (latitude == 0 && longitude == 0) return null;
  if (latitude < -90 || latitude > 90) return null;
  return LatLng(latitude, normalizeLongitude(longitude));
}
