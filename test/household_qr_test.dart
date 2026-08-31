import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/utility/household_qr.dart';

void main() {
  group('encode', () {
    test('round-trips a Firestore document id', () {
      const id = 'aB3xY9kLmNpQrStU';
      expect(HouseholdQr.tryDecode(HouseholdQr.encode(id)), id);
    });

    test('produces the canonical scheme, host and version', () {
      final uri = Uri.parse(HouseholdQr.encode('abc123'));
      expect(uri.scheme, 'jkkp');
      expect(uri.host, 'household');
      expect(uri.queryParameters['id'], 'abc123');
      expect(uri.queryParameters['v'], '1');
    });

    test('rejects an empty id rather than printing a dead sticker', () {
      expect(() => HouseholdQr.encode(''), throwsArgumentError);
      expect(() => HouseholdQr.encode('   '), throwsArgumentError);
    });
  });

  group('tryDecode', () {
    test('accepts legacy backend-era API URLs', () {
      expect(
        HouseholdQr.tryDecode(
          'https://schoolapp.netraverselabs.com/api/KhaneyPaniHouseHolds'
          '/MeterReading?HouseHoldId=3fa85f64-5717-4562-b3fc-2c963f66afa6',
        ),
        '3fa85f64-5717-4562-b3fc-2c963f66afa6',
      );
    });

    test('rejects foreign QR codes', () {
      for (final raw in <String>[
        'https://example.com/promo',
        'WIFI:S:CafeNet;T:WPA;P:hunter2;;',
        'just-some-text',
        'hello world',
        '',
        '{"id":"abc"}',
      ]) {
        expect(HouseholdQr.tryDecode(raw), isNull, reason: raw);
      }
    });

    test('rejects a canonical URI carrying an empty id', () {
      expect(HouseholdQr.tryDecode('jkkp://household?id=&v=1'), isNull);
      expect(HouseholdQr.tryDecode('jkkp://household?v=1'), isNull);
    });

    test('does not read the legacy key off a canonical URI', () {
      expect(HouseholdQr.tryDecode('jkkp://household?HouseHoldId=abc'), isNull);
    });

    test('tolerates surrounding whitespace and scheme casing', () {
      expect(HouseholdQr.tryDecode('  jkkp://household?id=abc&v=1  '), 'abc');
      expect(HouseholdQr.tryDecode('JKKP://HOUSEHOLD?id=abc&v=1'), 'abc');
    });

    test('survives malformed percent-escapes without throwing', () {
      expect(() => HouseholdQr.tryDecode('jkkp://household?id=%zz'),
          returnsNormally);
    });
  });
}
