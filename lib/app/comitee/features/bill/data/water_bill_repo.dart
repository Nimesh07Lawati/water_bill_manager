import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_repo.dart';

abstract class WaterBillingRepository {
  Future<Either<Failure, PaginatedResult<WaterBillingModel>>> getWaterBilling();
}

final waterBillingRepositoryProvider = Provider<WaterBillingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterBillingRepositoryImpl(apiClient);
});

/// The committee's real per-unit rate for a household, read from the same
/// endpoint the add-reading form uses after a QR scan
/// (`TransactionDetailsByHouseHolds/{id}` → `amountPerUnit`). The bill
/// list payload carries no rate of its own, so this is what lets the bill
/// cards show the actual tariff instead of a figure reverse-engineered
/// from the total.
///
/// Keyed by household, so several bills for the same household share one
/// call. Deliberately **not** autoDispose, unlike
/// [transactionDetailsByHouseholdProvider]: bill tiles scroll in and out
/// of view, and an autoDispose family would refire the request every time
/// a card came back on screen.
///
/// Returns null instead of throwing when the rate can't be had — a
/// missing rate should hide one row, never break the card or the list
/// around it.
final householdRateProvider = FutureProvider.family<double?, String>((
  ref,
  householdId,
) async {
  if (householdId.isEmpty) return null;

  final repo = ref.read(meterReadingRepositoryProvider);
  final result = await repo.getTransactionDetailsByHousehold(householdId);

  return result.fold(
    (_) => null,
    // A zero rate means the API had nothing to report for this
    // household, not that water is free — treat it as absent.
    (details) => details.amountPerUnit > 0 ? details.amountPerUnit : null,
  );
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
