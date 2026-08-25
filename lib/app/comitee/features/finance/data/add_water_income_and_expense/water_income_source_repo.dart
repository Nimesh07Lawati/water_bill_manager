import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_income_source_model.dart';

abstract class WaterIncomeSourceRepository {
  Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
  getIncomeSources();
}

final waterIncomeSourceRepositoryProvider =
    Provider<WaterIncomeSourceRepository>((ref) {
      final firestore = ref.watch(firestoreProvider);
      return WaterIncomeSourceRepositoryImpl(firestore);
    });

class WaterIncomeSourceRepositoryImpl implements WaterIncomeSourceRepository {
  const WaterIncomeSourceRepositoryImpl(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _sources =>
      _firestore.collection('water_income_sources');

  @override
  Future<Either<Failure, PaginatedResult<WaterIncomeSourceModel>>>
  getIncomeSources() async {
    try {
      final snapshot = await _sources.get();
      final items = snapshot.docs
          .map((doc) => WaterIncomeSourceModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();

      return Right(
        PaginatedResult<WaterIncomeSourceModel>(
          items: items,
          totalItems: items.length,
          pageIndex: 1,
          pageSize: items.isEmpty ? 10 : items.length,
          totalPages: 1,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load income sources.'));
    }
  }
}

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

