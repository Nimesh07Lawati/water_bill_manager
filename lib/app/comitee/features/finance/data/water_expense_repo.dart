import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_expense_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_model.dart';

abstract class WaterExpenseRepository {
  Future<Either<Failure, PaginatedResult<WaterExpenseModel>>>
  getWaterExpenses();
  Future<Either<Failure, bool>> addWaterExpense(AddWaterExpenseRequest request);
}

final waterExpenseRepositoryProvider = Provider<WaterExpenseRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WaterExpenseRepositoryImpl(apiClient);
});

class WaterExpenseRepositoryImpl implements WaterExpenseRepository {
  const WaterExpenseRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterExpenseModel>>>
  getWaterExpenses() {
    return _apiClient.get<PaginatedResult<WaterExpenseModel>>(
      ApiConstants.filterWaterExpenses,
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterExpenseModel.fromJson,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> addWaterExpense(
    AddWaterExpenseRequest request,
  ) {
    return _apiClient.post<bool>(
      ApiConstants.addWaterExpenses,
      data: request.toJson(),
      parser: (data) => true,
    );
  }
}

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. ---
// class WaterExpenseRepositoryImpl implements WaterExpenseRepository {
//   const WaterExpenseRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _expenses =>
//       _firestore.collection('water_expenses');
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterExpenseModel>>>
//   getWaterExpenses() async {
//     try {
//       final snapshot =
//           await _expenses.orderBy('expensesDate', descending: true).get();
//       final items = snapshot.docs
//           .map((doc) =>
//               WaterExpenseModel.fromJson({...doc.data(), 'id': doc.id}))
//           .toList();
//
//       return Right(
//         PaginatedResult<WaterExpenseModel>(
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
//       return const Left(UnknownFailure('Failed to load water expenses.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, bool>> addWaterExpense(
//     AddWaterExpenseRequest request,
//   ) async {
//     try {
//       await _expenses.add(request.toJson());
//       return const Right(true);
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to add water expense.'));
//     }
//   }
// }
