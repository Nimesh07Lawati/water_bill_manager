import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_income_source_model.dart';

abstract class WaterIncomeSourceRepository {
  Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
  getIncomeSources();
}

final waterIncomeSourceRepositoryProvider =
    Provider<WaterIncomeSourceRepository>((ref) {
      final apiClient = ref.watch(apiClientProvider);
      return WaterIncomeSourceRepositoryImpl(apiClient);
    });

class WaterIncomeSourceRepositoryImpl implements WaterIncomeSourceRepository {
  const WaterIncomeSourceRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
  getIncomeSources() {
    return _apiClient.get<PaginatedResult<WaterIncomeSourceModel>>(
      ApiConstants.filterWaterIncomeSource,
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterIncomeSourceModel.fromJson,
      ),
    );
  }
}

// --- Static client-side catalogue, kept for reference. This was the
// --- stand-in while the backend had no income source table: the dropdown
// --- rendered empty otherwise and no income could be recorded at all.
// --- Note that ids written into past income records came from this list,
// --- so they will not match server-issued ids. ---
// const _defaultIncomeSources = <WaterIncomeSourceModel>[
//   WaterIncomeSourceModel(id: 'water-tariff', name: 'Water Tariff Collection'),
//   WaterIncomeSourceModel(id: 'new-connection', name: 'New Connection Fee'),
//   WaterIncomeSourceModel(id: 'reconnection', name: 'Reconnection Fee'),
//   WaterIncomeSourceModel(id: 'late-payment-fine', name: 'Late Payment Fine'),
//   WaterIncomeSourceModel(id: 'meter-sales', name: 'Meter Sales'),
//   WaterIncomeSourceModel(id: 'government-grant', name: 'Government Grant'),
//   WaterIncomeSourceModel(id: 'donation', name: 'Donation'),
//   WaterIncomeSourceModel(id: 'membership-fee', name: 'Membership Fee'),
//   WaterIncomeSourceModel(id: 'bank-interest', name: 'Bank Interest'),
//   WaterIncomeSourceModel(id: 'other-income', name: 'Other Income'),
// ];
//
// class WaterIncomeSourceRepositoryImpl implements WaterIncomeSourceRepository {
//   const WaterIncomeSourceRepositoryImpl();
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
//   getIncomeSources() async {
//     return Right(
//       PaginatedResult<WaterIncomeSourceModel>(
//         items: _defaultIncomeSources,
//         totalItems: _defaultIncomeSources.length,
//         pageIndex: 1,
//         pageSize: _defaultIncomeSources.length,
//         totalPages: 1,
//       ),
//     );
//   }
// }

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. Requires the `water_income_sources` collection to
// --- actually be seeded. ---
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
