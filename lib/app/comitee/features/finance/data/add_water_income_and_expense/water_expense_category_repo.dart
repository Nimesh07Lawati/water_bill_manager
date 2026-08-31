import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_expense_category_model.dart';

abstract class WaterExpenseCategoryRepository {
  Future<Either<Failure, PaginatedResult<WaterExpenseCategoryModel>>>
  getExpenseCategories();
}

final waterExpenseCategoryRepositoryProvider =
    Provider<WaterExpenseCategoryRepository>((ref) {
      final apiClient = ref.watch(apiClientProvider);
      return WaterExpenseCategoryRepositoryImpl(apiClient);
    });

class WaterExpenseCategoryRepositoryImpl
    implements WaterExpenseCategoryRepository {
  const WaterExpenseCategoryRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<WaterExpenseCategoryModel>>>
  getExpenseCategories() {
    return _apiClient.get<PaginatedResult<WaterExpenseCategoryModel>>(
      ApiConstants.filterWaterExpensesCategory,
      parser: (data) => PaginatedResult.fromJson(
        (data as JsonMap)['Data'] as JsonMap,
        WaterExpenseCategoryModel.fromJson,
      ),
    );
  }
}

// --- Static client-side catalogue, kept for reference. This was the
// --- stand-in while the backend had no expense category table: the
// --- dropdown rendered empty otherwise and no expense could be recorded
// --- at all. Note that ids written into past expense records came from
// --- this list, so they will not match server-issued ids. ---
// const _defaultExpenseCategories = <WaterExpenseCategoryModel>[
//   WaterExpenseCategoryModel(id: 'staff-salary', name: 'Staff Salary'),
//   WaterExpenseCategoryModel(id: 'electricity', name: 'Electricity Bill'),
//   WaterExpenseCategoryModel(
//     id: 'pipeline-maintenance',
//     name: 'Pipeline Repair & Maintenance',
//   ),
//   WaterExpenseCategoryModel(
//     id: 'water-treatment',
//     name: 'Water Treatment & Chemicals',
//   ),
//   WaterExpenseCategoryModel(id: 'meter-purchase', name: 'Meter Purchase'),
//   WaterExpenseCategoryModel(id: 'equipment', name: 'Equipment & Tools'),
//   WaterExpenseCategoryModel(
//     id: 'transportation',
//     name: 'Transportation & Fuel',
//   ),
//   WaterExpenseCategoryModel(
//     id: 'office-admin',
//     name: 'Office & Administration',
//   ),
//   WaterExpenseCategoryModel(id: 'bank-charges', name: 'Bank Charges'),
//   WaterExpenseCategoryModel(id: 'other-expense', name: 'Other Expense'),
// ];
//
// class WaterExpenseCategoryRepositoryImpl
//     implements WaterExpenseCategoryRepository {
//   const WaterExpenseCategoryRepositoryImpl();
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterExpenseCategoryModel>>>
//   getExpenseCategories() async {
//     return Right(
//       PaginatedResult<WaterExpenseCategoryModel>(
//         items: _defaultExpenseCategories,
//         totalItems: _defaultExpenseCategories.length,
//         pageIndex: 1,
//         pageSize: _defaultExpenseCategories.length,
//         totalPages: 1,
//       ),
//     );
//   }
// }

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. Requires the `water_expense_categories` collection
// --- to actually be seeded. ---
// class WaterExpenseCategoryRepositoryImpl
//     implements WaterExpenseCategoryRepository {
//   const WaterExpenseCategoryRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _categories =>
//       _firestore.collection('water_expense_categories');
//
//   @override
//   Future<Either<Failure, PaginatedResult<WaterExpenseCategoryModel>>>
//   getExpenseCategories() async {
//     try {
//       final snapshot = await _categories.get();
//       final items = snapshot.docs
//           .map((doc) =>
//               WaterExpenseCategoryModel.fromJson({...doc.data(), 'id': doc.id}))
//           .toList();
//
//       return Right(
//         PaginatedResult<WaterExpenseCategoryModel>(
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
//       return const Left(UnknownFailure('Failed to load expense categories.'));
//     }
//   }
// }
