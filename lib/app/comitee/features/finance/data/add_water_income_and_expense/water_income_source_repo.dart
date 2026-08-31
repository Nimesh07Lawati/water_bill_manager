import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_income_source_model.dart';

abstract class WaterIncomeSourceRepository {
  Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
  getIncomeSources();
}

/// Static income source catalogue.
///
/// Served client-side rather than from Firestore: the `water_income_sources`
/// collection was never seeded, so the source dropdown rendered empty and no
/// income could be recorded at all. This is the same approach already used
/// for `_defaultTariffPlans` in `household_repo.dart`.
///
/// TODO: replace with Firestore-backed sources once income source management
/// is built on the admin side.
///
/// **These ids are permanent.** Every income record stores the id it was
/// saved with, so changing or removing one orphans historical records. To
/// retire a source, stop offering it here but leave the entry in place;
/// only ever append new ones.
const _defaultIncomeSources = <WaterIncomeSourceModel>[
  WaterIncomeSourceModel(id: 'water-tariff', name: 'Water Tariff Collection'),
  WaterIncomeSourceModel(id: 'new-connection', name: 'New Connection Fee'),
  WaterIncomeSourceModel(id: 'reconnection', name: 'Reconnection Fee'),
  WaterIncomeSourceModel(id: 'late-payment-fine', name: 'Late Payment Fine'),
  WaterIncomeSourceModel(id: 'meter-sales', name: 'Meter Sales'),
  WaterIncomeSourceModel(id: 'government-grant', name: 'Government Grant'),
  WaterIncomeSourceModel(id: 'donation', name: 'Donation'),
  WaterIncomeSourceModel(id: 'membership-fee', name: 'Membership Fee'),
  WaterIncomeSourceModel(id: 'bank-interest', name: 'Bank Interest'),
  WaterIncomeSourceModel(id: 'other-income', name: 'Other Income'),
];

final waterIncomeSourceRepositoryProvider =
    Provider<WaterIncomeSourceRepository>((ref) {
      return const WaterIncomeSourceRepositoryImpl();
    });

class WaterIncomeSourceRepositoryImpl implements WaterIncomeSourceRepository {
  const WaterIncomeSourceRepositoryImpl();

  @override
  Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
  getIncomeSources() async {
    return Right(
      PaginatedResult<WaterIncomeSourceModel>(
        items: _defaultIncomeSources,
        totalItems: _defaultIncomeSources.length,
        pageIndex: 1,
        pageSize: _defaultIncomeSources.length,
        totalPages: 1,
      ),
    );
  }
}

// --- Firestore-backed implementation, kept for when income source
// --- management is built and the `water_income_sources` collection is
// --- actually populated. ---
// class WaterIncomeSourceRepositoryImpl implements WaterIncomeSourceRepository {
//   const WaterIncomeSourceRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _sources =>
//       _firestore.collection('water_income_sources');
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
//   getIncomeSources() async {
//     try {
//       final snapshot = await _sources.get();
//       final items = snapshot.docs
//           .map((doc) =>
//               WaterIncomeSourceModel.fromJson({...doc.data(), 'id': doc.id}))
//           .toList();
//
//       return Right(
//         PaginatedResult<WaterIncomeSourceModel>(
//           items: items,
//           totalItems: items.length,
//           pageIndex: 1,
//           pageSize: items.isEmpty ? 10 : items.length,
//           totalPages: 1,
//         ),
//       );
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load income sources.'));
//     }
//   }
// }

// --- OLD Dio/API-based implementation, kept for reference / future API restore ---
// class WaterIncomeSourceRepositoryImpl implements WaterIncomeSourceRepository {
//   WaterIncomeSourceRepositoryImpl(this._apiClient);
//   final ApiClient _apiClient;
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
//   getIncomeSources() {
//     return _apiClient.get<PaginatedResult<WaterIncomeSourceModel>>(
//       ApiConstants.filterWaterIncomeSource,
//       parser: (data) => PaginatedResult.fromJson(
//         (data as JsonMap)['Data'] as JsonMap,
//         WaterIncomeSourceModel.fromJson,
//       ),
//     );
//   }
// }
