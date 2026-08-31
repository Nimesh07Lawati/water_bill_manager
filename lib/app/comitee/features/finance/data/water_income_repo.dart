import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/add_water_income_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_income_model.dart';

abstract class WaterIncomeRepository {
  Future<Either<Failure, PaginatedResult<WaterIncomeItem>>> getWaterIncome();
  Future<Either<Failure, bool>> addWaterIncome(AddWaterIncomeRequest request);
}

final waterIncomeRepositoryProvider = Provider<WaterIncomeRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterIncomeRepositoryImpl(apiClient);
});

class WaterIncomeRepositoryImpl implements WaterIncomeRepository {
  const WaterIncomeRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterIncomeItem>>> getWaterIncome() {
    return _apiClient.get<PaginatedResult<WaterIncomeItem>>(
      ApiConstants.filterWaterIncome,
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterIncomeItem.fromJson,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> addWaterIncome(AddWaterIncomeRequest request) {
    return _apiClient.post<bool>(
      ApiConstants.addWaterIncome,
      data: request.toJson(),
      parser: (data) => true,
    );
  }
}

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. ---
// class WaterIncomeRepositoryImpl implements WaterIncomeRepository {
//   const WaterIncomeRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _incomes =>
//       _firestore.collection('water_incomes');
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterIncomeItem>>>
//   getWaterIncome() async {
//     try {
//       final snapshot =
//           await _incomes.orderBy('incomeDate', descending: true).get();
//       final items = snapshot.docs
//           .map((doc) => WaterIncomeItem.fromJson({...doc.data(), 'id': doc.id}))
//           .toList();
//
//       return Right(
//         PaginatedResult<WaterIncomeItem>(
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
//       return const Left(UnknownFailure('Failed to load water income.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, bool>> addWaterIncome(
//     AddWaterIncomeRequest request,
//   ) async {
//     try {
//       await _incomes.add(request.toJson());
//       return const Right(true);
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to add water income.'));
//     }
//   }
// }
