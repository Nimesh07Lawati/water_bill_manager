import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_list_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/transaction_detail_model.dart';

abstract class MeterReadingRepository {
  Future<Either<Failure, MeterReadingItem>> getMeterReadingByHousehold(
    String householdId,
  );

  /// Fetches the previous reading + current per-unit rate for a
  /// household, used to prefill the add-reading form after a QR scan.
  /// The household id is a path segment here, not a query param:
  /// .../TransactionDetailsByHouseHolds/{householdId}
  Future<Either<Failure, TransactionDetails>> getTransactionDetailsByHousehold(
    String householdId,
  );

  Future<Either<Failure, bool>> addMeterReading(AddMeterReadingRequest request);

  /// Removes a meter reading. The id is a trailing path segment.
  Future<Either<Failure, Unit>> deleteMeterReading(String id);

  /// Replaces a meter reading. The update schema is identical to the add
  /// one, so [AddMeterReadingRequest] serves both — every field is sent,
  /// which makes this a full replacement rather than a partial patch.
  Future<Either<Failure, Unit>> updateMeterReading(
    String id,
    AddMeterReadingRequest request,
  );

  Future<Either<Failure, MeterReadingListData>> getRecentMeterReadings({
    int pageSize = 5,
  });
}

/// The 3 most recent meter readings across all households, for the
/// home page's Recent Activity section.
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

/// Server-side total number of meter readings, for the employee
/// dashboard's stat tile. [recentMeterReadingsProvider] throws the count
/// away, so this asks for the smallest page it can and keeps only the
/// total — no need to pull rows the tile won't show.
final meterReadingTotalProvider = FutureProvider.autoDispose<int>((ref) async {
  final repo = ref.read(meterReadingRepositoryProvider);
  final result = await repo.getRecentMeterReadings(pageSize: 1);
  return result.fold((failure) => throw failure, (data) => data.totalItems);
});

final meterReadingRepositoryProvider = Provider<MeterReadingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MeterReadingRepositoryImpl(apiClient);
});

/// Fetches previous reading + amount-per-unit for a household, keyed
/// by householdId. Use after a QR scan to prefill the reading form.
final transactionDetailsByHouseholdProvider = FutureProvider.autoDispose
    .family<TransactionDetails, String>((ref, householdId) async {
      final repo = ref.read(meterReadingRepositoryProvider);
      final result = await repo.getTransactionDetailsByHousehold(householdId);
      return result.fold((failure) => throw failure, (item) => item);
    });

/// Fetches the (root-level) meter reading record for a household —
/// distinct from [transactionDetailsByHouseholdProvider]: this hits
/// `.../KhaneyPaniHouseHolds/MeterReading?HouseHoldId=` and carries
/// `staffId`, `currentReading`, `amount`, etc. Used after a QR scan to
/// pre-lock the staff field alongside the household field.
final meterReadingByHouseholdProvider = FutureProvider.autoDispose
    .family<MeterReadingItem, String>((ref, householdId) async {
      final repo = ref.read(meterReadingRepositoryProvider);
      final result = await repo.getMeterReadingByHousehold(householdId);
      return result.fold((failure) => throw failure, (item) => item);
    });

class MeterReadingRepositoryImpl implements MeterReadingRepository {
  const MeterReadingRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, MeterReadingItem>> getMeterReadingByHousehold(
    String householdId,
  ) {
    return _apiClient.get<MeterReadingItem>(
      ApiConstants.filterMeterReading,
      queryParameters: {'HouseHoldId': householdId},
      // Root-level object, not nested under 'Data' — parse directly.
      parser: (data) => MeterReadingItem.fromJson(data),
    );
  }

  @override
  Future<Either<Failure, TransactionDetails>> getTransactionDetailsByHousehold(
    String householdId,
  ) {
    return _apiClient.get<TransactionDetails>(
      '${ApiConstants.transactionDetailsByHousehold}/$householdId',
      parser: (data) => TransactionDetails.fromJson(data),
    );
  }

  @override
  Future<Either<Failure, bool>> addMeterReading(
    AddMeterReadingRequest request,
  ) {
    return _apiClient.post<bool>(
      ApiConstants.addMeterReading,
      data: request.toJson(),
      parser: (data) => true,
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteMeterReading(String id) {
    return _apiClient.delete<Unit>(
      '${ApiConstants.deleteMeterReading}/$id',
      parser: (_) => unit,
    );
  }

  @override
  Future<Either<Failure, Unit>> updateMeterReading(
    String id,
    AddMeterReadingRequest request,
  ) {
    return _apiClient.patch<Unit>(
      '${ApiConstants.updateMeterReading}/$id',
      data: request.toJson(),
      parser: (_) => unit,
    );
  }

  @override
  Future<Either<Failure, MeterReadingListData>> getRecentMeterReadings({
    int pageSize = 5,
  }) {
    return _apiClient.get<MeterReadingListData>(
      ApiConstants.filterMeterReading,
      queryParameters: {'PageIndex': 1, 'PageSize': pageSize},
      // Same endpoint as getMeterReadingByHousehold, just without the
      // HouseHoldId filter — assumes it falls back to a paginated list.
      // If the server rejects a bare call with no HouseHoldId, this needs
      // an actual dedicated endpoint instead.
      parser: (data) =>
          MeterReadingListData.fromJson(data['Data'] as Map<String, dynamic>),
    );
  }
}

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. Note that amountPerUnit had no Firestore source
// --- and was hardcoded to 0 there; the API computes it server-side. ---
// class MeterReadingRepositoryImpl implements MeterReadingRepository {
//   const MeterReadingRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _readings =>
//       _firestore.collection('meter_readings');
//
//   @override
//   Future<Either<Failure, MeterReadingItem>> getMeterReadingByHousehold(
//     String householdId,
//   ) async {
//     try {
//       final snapshot = await _readings
//           .where('householdId', isEqualTo: householdId)
//           .orderBy('readingDate', descending: true)
//           .limit(1)
//           .get();
//
//       if (snapshot.docs.isEmpty) {
//         return const Left(
//           ServerFailure('No meter reading found for this household.'),
//         );
//       }
//
//       final doc = snapshot.docs.first;
//       return Right(MeterReadingItem.fromJson({...doc.data(), 'id': doc.id}));
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load meter reading.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, TransactionDetails>> getTransactionDetailsByHousehold(
//     String householdId,
//   ) async {
//     try {
//       final snapshot = await _readings
//           .where('householdId', isEqualTo: householdId)
//           .orderBy('readingDate', descending: true)
//           .limit(1)
//           .get();
//
//       final previousReading = snapshot.docs.isEmpty
//           ? 0.0
//           : (snapshot.docs.first.data()['currentReading'] as num?)
//                     ?.toDouble() ??
//                 0.0;
//
//       const amountPerUnit = 0.0;
//
//       return Right(
//         TransactionDetails(
//           previousReading: previousReading,
//           amountPerUnit: amountPerUnit,
//         ),
//       );
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load transaction details.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, bool>> addMeterReading(
//     AddMeterReadingRequest request,
//   ) async {
//     try {
//       await _readings.add(request.toJson());
//       return const Right(true);
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to add meter reading.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, MeterReadingListData>> getRecentMeterReadings({
//     int pageSize = 5,
//   }) async {
//     try {
//       final snapshot = await _readings
//           .orderBy('readingDate', descending: true)
//           .limit(pageSize)
//           .get();
//
//       final items = snapshot.docs
//           .map(
//             (doc) => MeterReadingItem.fromJson({...doc.data(), 'id': doc.id}),
//           )
//           .toList();
//
//       return Right(
//         MeterReadingListData(
//           items: items,
//           totalItems: items.length,
//           pageIndex: 1,
//           pageSize: pageSize,
//           totalPages: 1,
//           firstPage: 1,
//           lastPage: 1,
//         ),
//       );
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load recent readings.'));
//     }
//   }
// }
