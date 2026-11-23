// The map view crashed on open with
//   'east <= maxLongitude': The east longitude can't be bigger than 180.0: 378.0521
// because a household had been saved with an unwrapped longitude. latlong2's
// LatLng stores whatever it is handed, so nothing objected until LatLngBounds
// asserted. These pin the fold, and the cases where folding would be wrong.

import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/utility/geo_coordinates.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';

/// Built through [HouseholdItem.fromJson] rather than the constructor so the
/// test does not have to track every unrelated field the model carries.
HouseholdItem _household({required double lat, required double lng}) =>
    HouseholdItem.fromJson(<String, dynamic>{
      'id': '1',
      'consumerName': 'Raju Rai',
      'latitude': lat,
      'longitude': lng,
    });

void main() {
  group('normalizeLongitude', () {
    test('leaves an in-range longitude exactly as it is', () {
      // No float drift on the common path — a Nepal longitude must survive
      // byte for byte, or every marker shifts a hair.
      expect(normalizeLongitude(85.3240), 85.3240);
      expect(normalizeLongitude(-180), -180);
      expect(normalizeLongitude(180), 180);
      expect(normalizeLongitude(0), 0);
    });

    test('folds the value that crashed the map', () {
      expect(normalizeLongitude(378.0521), closeTo(18.0521, 1e-9));
    });

    test('folds in both directions and across several laps', () {
      expect(normalizeLongitude(-200), closeTo(160, 1e-9));
      expect(normalizeLongitude(360), closeTo(0, 1e-9));
      expect(normalizeLongitude(85.324 + 720), closeTo(85.324, 1e-9));
      expect(normalizeLongitude(-85.324 - 360), closeTo(-85.324, 1e-9));
    });

    test('always lands inside the range LatLngBounds will accept', () {
      for (var raw = -1080.0; raw <= 1080.0; raw += 7.3) {
        final folded = normalizeLongitude(raw);
        expect(folded, greaterThanOrEqualTo(-180), reason: 'from $raw');
        expect(folded, lessThanOrEqualTo(180), reason: 'from $raw');
      }
    });
  });

  group('toLatLng', () {
    test('accepts a real location', () {
      final point = toLatLng(26.9, 87.3);
      expect(point, isNotNull);
      expect(point!.latitude, 26.9);
      expect(point.longitude, 87.3);
    });

    test('folds the longitude on the way through', () {
      expect(toLatLng(26.9, 378.0521)!.longitude, closeTo(18.0521, 1e-9));
    });

    test('rejects an out-of-range latitude instead of folding it', () {
      // Latitude is not cyclical — past the pole there is nowhere to wrap
      // to, so the record is simply unusable.
      expect(toLatLng(91, 85.3), isNull);
      expect(toLatLng(-91, 85.3), isNull);
    });

    test('treats (0, 0) as the API\'s "not set" sentinel', () {
      expect(toLatLng(0, 0), isNull);
    });

    test('rejects NaN and infinity', () {
      expect(toLatLng(double.nan, 85.3), isNull);
      expect(toLatLng(26.9, double.nan), isNull);
      expect(toLatLng(double.infinity, 85.3), isNull);
      expect(toLatLng(26.9, double.infinity), isNull);
    });
  });

  group('HouseholdItem.location', () {
    test('a household with the bad longitude is mappable again', () {
      final item = _household(lat: 26.9, lng: 378.0521);
      expect(item.hasLocation, isTrue);
      expect(item.location!.longitude, closeTo(18.0521, 1e-9));
    });

    test('a household with no coordinates still reports none', () {
      expect(_household(lat: 0, lng: 0).hasLocation, isFalse);
      expect(_household(lat: 0, lng: 0).location, isNull);
    });

    test('a household with a broken latitude is excluded from the map', () {
      // hasLocation is what the map filters on, so an unusable record has to
      // fail it — otherwise location! would throw on the marker layer.
      expect(_household(lat: 999, lng: 85.3).hasLocation, isFalse);
    });

    test('a normal household is untouched', () {
      final item = _household(lat: 26.9, lng: 87.3);
      expect(item.hasLocation, isTrue);
      expect(item.location!.latitude, 26.9);
      expect(item.location!.longitude, 87.3);
    });
  });
}
