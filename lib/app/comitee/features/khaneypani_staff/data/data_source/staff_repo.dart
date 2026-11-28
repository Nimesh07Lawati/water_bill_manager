import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/add_staff_request.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_list_data.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart';

abstract class StaffRepository {
  /// Fetches a paginated list of staff, optionally filtered by [search].
  Future<Either<Failure, StaffListData>> getStaffList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  });

  /// Creates a new staff member.
  Future<Either<Failure, StaffModel>> addStaff(AddStaffRequest request);

  /// Resolves a staffId (e.g. from a meter reading record) into a
  /// [StaffModel]. There's no dedicated get-by-id endpoint, so this pulls
  /// a page of staff and matches locally — replace with a real backend
  /// call if the staff list can exceed [pageSize].
  /// Returns `Right(null)` if no match is found (not a failure case).
  Future<Either<Failure, StaffModel?>> getStaffById(
    String staffId, {
    int pageSize = 100,
  });
}

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return StaffRepositoryImpl(apiClient);
});

/// Staff as select-field options: one large unfiltered page, so a dropdown
/// can search them in place rather than opening a paginated sheet.
///
/// Auto-disposed so a form reopened after a staff member was added sees
/// them, instead of caching the roster for the life of the process.
final staffOptionsProvider = FutureProvider.autoDispose<List<StaffModel>>((
  ref,
) async {
  final repo = ref.watch(staffRepositoryProvider);
  final result = await repo.getStaffList(pageSize: 200);
  return result.fold((failure) => throw failure, (data) => data.items);
});

class StaffRepositoryImpl implements StaffRepository {
  const StaffRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, StaffListData>> getStaffList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  }) {
    return _apiClient.get<StaffListData>(
      ApiConstants.filterStaff,
      queryParameters: {
        'PageIndex': pageIndex,
        'PageSize': pageSize,
        if (search != null && search.isNotEmpty) 'Search': search,
      },
      parser: (data) =>
          StaffListData.fromJson(data['Data'] as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, StaffModel>> addStaff(AddStaffRequest request) {
    return _apiClient.post<StaffModel>(
      ApiConstants.addStaff,
      data: request.toJson(),
      parser: (data) =>
          StaffModel.fromJson(data['Data'] as Map<String, dynamic>),
    );
  }

  @override
  Future<Either<Failure, StaffModel?>> getStaffById(
    String staffId, {
    int pageSize = 100,
  }) async {
    final result = await getStaffList(pageSize: pageSize);
    return result.fold(
      Left.new,
      (data) => Right(data.items.where((s) => s.id == staffId).firstOrNull),
    );
  }
}

// --- Firestore-backed implementation, kept for reference / future
// --- Firebase restore. Note that addStaff there only wrote the staff
// --- record — it did NOT provision a Firebase Auth login, so staff added
// --- that way could not sign in. ---
// class StaffRepositoryImpl implements StaffRepository {
//   const StaffRepositoryImpl(this._firestore);
//   final FirebaseFirestore _firestore;
//
//   CollectionReference<Map<String, dynamic>> get _staff =>
//       _firestore.collection('staff');
//
//   @override
//   Future<Either<Failure, StaffListData>> getStaffList({
//     int pageIndex = 1,
//     int pageSize = 10,
//     String? search,
//   }) async {
//     try {
//       final snapshot = await _staff.orderBy('fullName').get();
//
//       var items = snapshot.docs
//           .map((doc) => StaffModel.fromJson({...doc.data(), 'id': doc.id}))
//           .toList();
//
//       if (search != null && search.isNotEmpty) {
//         final query = search.toLowerCase();
//         items = items
//             .where(
//               (s) =>
//                   s.id == search ||
//                   s.fullName.toLowerCase().contains(query) ||
//                   s.employeeCode.toLowerCase().contains(query),
//             )
//             .toList();
//       }
//
//       final totalItems = items.length;
//       final totalPages = totalItems == 0 ? 1 : (totalItems / pageSize).ceil();
//       final start = ((pageIndex - 1) * pageSize).clamp(0, totalItems);
//       final end = (start + pageSize).clamp(0, totalItems);
//       final pageItems = items.sublist(start, end);
//
//       return Right(
//         StaffListData(
//           items: pageItems,
//           totalItems: totalItems,
//           pageIndex: pageIndex,
//           pageSize: pageSize,
//           totalPages: totalPages,
//           firstPage: 1,
//           lastPage: totalPages,
//           previousPage: pageIndex > 1 ? pageIndex - 1 : null,
//           nextPage: pageIndex < totalPages ? pageIndex + 1 : null,
//         ),
//       );
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load staff list.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, StaffModel>> addStaff(AddStaffRequest request) async {
//     try {
//       final docRef = await _staff.add(request.toJson());
//       final doc = await docRef.get();
//       return Right(StaffModel.fromJson({...doc.data()!, 'id': doc.id}));
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to add staff.'));
//     }
//   }
//
//   @override
//   Future<Either<Failure, StaffModel?>> getStaffById(
//     String staffId, {
//     int pageSize = 100,
//   }) async {
//     try {
//       final doc = await _staff.doc(staffId).get();
//       if (!doc.exists) return const Right(null);
//       return Right(StaffModel.fromJson({...doc.data()!, 'id': doc.id}));
//     } on FirebaseException catch (e) {
//       return Left(mapFirebaseExceptionToFailure(e));
//     } catch (_) {
//       return const Left(UnknownFailure('Failed to load staff.'));
//     }
//   }
// }
