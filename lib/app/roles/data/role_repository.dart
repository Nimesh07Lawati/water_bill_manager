import 'package:fpdart/fpdart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/roles/data/role_model.dart';

abstract class RoleRepository {
  Future<Either<Failure, PaginatedResult<RoleModel>>> getAllRoles();
}

final roleRepositoryProvider = Provider<RoleRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return RoleRepositoryImpl(apiClient);
});

class RoleRepositoryImpl implements RoleRepository {
  const RoleRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<RoleModel>>> getAllRoles() {
    return _apiClient.get<PaginatedResult<RoleModel>>(
      ApiConstants.allRoles,
      parser: (data) =>
          PaginatedResult.fromJson(data as JsonMap, RoleModel.fromJson),
    );
  }
}

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. ---
// class RoleRepositoryImpl implements RoleRepository {
//   const RoleRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _roles =>
//       _firestore.collection('roles');
//
//   @override
//   Future<Either<Failure, PaginatedResult<RoleModel>>> getAllRoles() async {
//     try {
//       final snapshot = await _roles.get();
//       final items = snapshot.docs
//           .map((doc) => RoleModel.fromJson({...doc.data(), 'Id': doc.id}))
//           .toList();
//
//       return Right(
//         PaginatedResult<RoleModel>(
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
//       return const Left(UnknownFailure('Failed to load roles.'));
//     }
//   }
// }
