import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';

abstract class WaterBillingRepository {
  Future<Either<Failure, PaginatedResult<WaterBillingModel>>> getWaterBilling();
}

final waterBillingRepositoryProvider = Provider<WaterBillingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterBillingRepositoryImpl(apiClient);
});

class WaterBillingRepositoryImpl implements WaterBillingRepository {
  const WaterBillingRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterBillingModel>>>
  getWaterBilling() {
    return _apiClient.get<PaginatedResult<WaterBillingModel>>(
      ApiConstants.filterWaterBilling,
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterBillingModel.fromJson,
      ),
    );
  }
}

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. ---
// class WaterBillingRepositoryImpl implements WaterBillingRepository {
//   const WaterBillingRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _billings =>
//       _firestore.collection('water_billings');
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterBillingModel>>>
//   getWaterBilling() async {
//     try {
//       final snapshot =
//           await _billings.orderBy('billDate', descending: true).get();
//       final items = snapshot.docs
//           .map((doc) =>
//               WaterBillingModel.fromJson({...doc.data(), 'id': doc.id}))
//           .toList();
//
//       return Right(
//         PaginatedResult<WaterBillingModel>(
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
//       return const Left(UnknownFailure('Failed to load water billings.'));
//     }
//   }
// }
