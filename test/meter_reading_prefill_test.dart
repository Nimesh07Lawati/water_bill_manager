import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/utility/household_qr.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/add_meter_reading.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/meter_reading_prefill.dart';

/// The two real stickers currently in the field, decoded from the printed
/// QR images. Both are legacy backend-era API URLs.
const _sticker1 =
    'https://schoolapp.netraverselabs.com/api/KhaneyPaniHouseHolds'
    '/MeterReading?HouseHoldId=46904604-76c8-4d61-ba7d-42a611ff5721';
const _sticker2 =
    'https://schoolapp.netraverselabs.com/api/KhaneyPaniHouseHolds'
    '/MeterReading?HouseHoldId=3ea7503b-ca05-4fdf-8f0d-638be1763482';

HouseholdItem _household(String id) => HouseholdItem(
      id: id,
      consumerId: 'c-$id',
      consumerName: 'Test Consumer',
      meterNumber: 'MTR-9001',
      familyMember: 4,
      contactNumber: '9800000000',
      email: '',
      provinceId: 1,
      districtId: 1,
      municipalityId: 1,
      vdcId: 0,
      wardNumber: 5,
      tole: 'Test Tole',
      registrationDate: '2081.01.01',
      latitude: 0,
      longitude: 0,
      qrCode: '',
    );

const _staff = StaffModel(
  id: 'staff-1',
  employeeCode: 'EMP-007',
  fullName: 'Ram Bahadur',
  gender: 1,
  dob: '',
  contactNumber: '',
  email: '',
  nid: '',
  address: '',
  imgUrl: '',
  joiningDate: '',
);

Future<void> _pump(WidgetTester tester, MeterReadingPrefill? prefill) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(home: AddMeterReadingPage(prefill: prefill)),
    ),
  );
  await tester.pump();
}

/// The picker rows are InkWells; a locked one has a null onTap.
bool _rowLocked(WidgetTester tester, String label) {
  final inkWell = tester.widget<InkWell>(
    find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first,
  );
  return inkWell.onTap == null;
}

void main() {
  group('scanned sticker payloads', () {
    test('both printed QRs decode to their household id', () {
      expect(
        HouseholdQr.tryDecode(_sticker1),
        '46904604-76c8-4d61-ba7d-42a611ff5721',
      );
      expect(
        HouseholdQr.tryDecode(_sticker2),
        '3ea7503b-ca05-4fdf-8f0d-638be1763482',
      );
    });
  });

  group('AddMeterReadingPage prefill', () {
    testWidgets('locks household and staff when both resolve', (tester) async {
      final id = HouseholdQr.tryDecode(_sticker1)!;
      await _pump(
        tester,
        MeterReadingPrefill(
          household: _household(id),
          previousReading: 1234,
          amountPerUnit: 25,
          staff: _staff,
        ),
      );

      expect(find.text('Test Consumer • Meter MTR-9001'), findsOneWidget);
      expect(find.text('Ram Bahadur • EMP-007'), findsOneWidget);
      expect(find.text('1234'), findsOneWidget); // previous reading prefilled

      expect(_rowLocked(tester, 'Test Consumer • Meter MTR-9001'), isTrue);
      expect(_rowLocked(tester, 'Ram Bahadur • EMP-007'), isTrue);

      // Two lock badges, two qr_code leading icons, no chevrons.
      expect(find.byIcon(Icons.lock_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.qr_code_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    });

    testWidgets('tapping a locked staff row opens no picker', (tester) async {
      await _pump(
        tester,
        MeterReadingPrefill(
          household: _household('h1'),
          previousReading: 10,
          amountPerUnit: 25,
          staff: _staff,
        ),
      );

      await tester.tap(find.text('Ram Bahadur • EMP-007'));
      await tester.pumpAndSettle();

      expect(find.text('Search staff...'), findsNothing);
      expect(find.text('Ram Bahadur • EMP-007'), findsOneWidget);
    });

    testWidgets('staff stays selectable when it could not be resolved',
        (tester) async {
      await _pump(
        tester,
        MeterReadingPrefill(
          household: _household('h1'),
          previousReading: 10,
          amountPerUnit: 25,
          staff: null,
        ),
      );

      expect(find.text('Tap to select staff'), findsOneWidget);
      expect(_rowLocked(tester, 'Tap to select staff'), isFalse);
      // Household still locked, staff not.
      expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    });

    testWidgets('nothing is locked without a prefill', (tester) async {
      await _pump(tester, null);

      expect(find.text('Tap to select a household'), findsOneWidget);
      expect(find.text('Tap to select staff'), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsNothing);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(2));
    });
  });
}
