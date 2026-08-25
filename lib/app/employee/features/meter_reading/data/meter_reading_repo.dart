import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_list_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/transaction_detail_model.dart';

abstract class MeterReadingRepository {
  Future<Either<Failure, MeterReadingItem>> getMeterReadingByHousehold(
    String householdId,
  );

  Future<Either<Failure, TransactionDetails>> getTransactionDetailsByHousehold(
    String householdId,
  );

  Future<Either<Failure, bool>> addMeterReading(AddMeterReadingRequest request);

  Future<Either<Failure, MeterReadingListData>> getRecentMeterReadings({
    int pageSize = 5,
  });
}

final recentMeterReadingsProvider =
    FutureProvider.autoDispose<List<MeterReadingItem>>((ref) async {
      final repo = ref.read(meterReadingRepositoryProvider);
      final result = await repo.getRecentMeterReadings(pageSize: 5);
      return result.fold((failure) => throw failure, (data) {
        final items = [...data.items]
          ..sort((a, b) => b.readingDate.compareTo(a.readingDate));
        return items.take(3).toList();
      });
    });

final meterReadingRepositoryProvider = Provider<MeterReadingRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return MeterReadingRepositoryImpl(firestore);
});

final transactionDetailsByHouseholdProvider = FutureProvider.autoDispose
    .family<TransactionDetails, String>((ref, householdId) async {
      final repo = ref.read(meterReadingRepositoryProvider);
      final result = await repo.getTransactionDetailsByHousehold(householdId);
      return result.fold((failure) => throw failure, (item) => item);
    });

final meterReadingByHouseholdProvider = FutureProvider.autoDispose
    .family<MeterReadingItem, String>((ref, householdId) async {
      final repo = ref.read(meterReadingRepositoryProvider);
      final result = await repo.getMeterReadingByHousehold(householdId);
      return result.fold((failure) => throw failure, (item) => item);
    });

class MeterReadingRepositoryImpl implements MeterReadingRepository {
  const MeterReadingRepositoryImpl(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _readings =>
      _firestore.collection('meter_readings');

  @override
  Future<Either<Failure, MeterReadingItem>> getMeterReadingByHousehold(
    String householdId,
  ) async {
    try {
      final snapshot = await _readings
          .where('householdId', isEqualTo: householdId)
          .orderBy('readingDate', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return const Left(
          ServerFailure('No meter reading found for this household.'),
        );
      }

      final doc = snapshot.docs.first;
      return Right(MeterReadingItem.fromJson({...doc.data(), 'id': doc.id}));
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load meter reading.'));
    }
  }

  @override
  Future<Either<Failure, TransactionDetails>> getTransactionDetailsByHousehold(
    String householdId,
  ) async {
    try {
      final snapshot = await _readings
          .where('householdId', isEqualTo: householdId)
          .orderBy('readingDate', descending: true)
          .limit(1)
          .get();

      final previousReading = snapshot.docs.isEmpty
          ? 0.0
          : (snapshot.docs.first.data()['currentReading'] as num?)
                    ?.toDouble() ??
                0.0;

      // TODO: amountPerUnit has no source in Firestore yet — the old API
      // computed it server-side, presumably from the household's assigned
      // water tariff plan (see AddHouseholdRequest.waterTariffPlanId).
      // Once households store their tariffPlanId and water_tariff_plans
      // docs store a rate field, look both up here instead of hardcoding.
      const amountPerUnit = 0.0;

      return Right(
        TransactionDetails(
          previousReading: previousReading,
          amountPerUnit: amountPerUnit,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load transaction details.'));
    }
  }

  @override
  Future<Either<Failure, bool>> addMeterReading(
    AddMeterReadingRequest request,
  ) async {
    try {
      await _readings.add(request.toJson());
      return const Right(true);
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to add meter reading.'));
    }
  }

  @override
  Future<Either<Failure, MeterReadingListData>> getRecentMeterReadings({
    int pageSize = 5,
  }) async {
    try {
      final snapshot = await _readings
          .orderBy('readingDate', descending: true)
          .limit(pageSize)
          .get();

      final items = snapshot.docs
          .map(
            (doc) => MeterReadingItem.fromJson({...doc.data(), 'id': doc.id}),
          )
          .toList();

      return Right(
        MeterReadingListData(
          items: items,
          totalItems: items.length,
          pageIndex: 1,
          pageSize: pageSize,
          totalPages: 1,
          firstPage: 1,
          lastPage: 1,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load recent readings.'));
    }
  }
}
