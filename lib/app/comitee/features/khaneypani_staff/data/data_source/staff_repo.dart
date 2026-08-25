import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/add_staff_request.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_list_data.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart';

abstract class StaffRepository {
  Future<Either<Failure, StaffListData>> getStaffList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  });

  Future<Either<Failure, StaffModel>> addStaff(AddStaffRequest request);

  Future<Either<Failure, StaffModel?>> getStaffById(
    String staffId, {
    int pageSize = 100,
  });
}

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return StaffRepositoryImpl(firestore);
});

class StaffRepositoryImpl implements StaffRepository {
  const StaffRepositoryImpl(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _staff =>
      _firestore.collection('staff');

  @override
  Future<Either<Failure, StaffListData>> getStaffList({
    int pageIndex = 1,
    int pageSize = 10,
    String? search,
  }) async {
    try {
      final snapshot = await _staff.orderBy('fullName').get();

      var items = snapshot.docs
          .map((doc) => StaffModel.fromJson({...doc.data(), 'id': doc.id}))
          .toList();

      if (search != null && search.isNotEmpty) {
        final query = search.toLowerCase();
        items = items
            .where(
              (s) =>
                  s.id == search ||
                  s.fullName.toLowerCase().contains(query) ||
                  s.employeeCode.toLowerCase().contains(query),
            )
            .toList();
      }

      final totalItems = items.length;
      final totalPages = totalItems == 0 ? 1 : (totalItems / pageSize).ceil();
      final start = ((pageIndex - 1) * pageSize).clamp(0, totalItems);
      final end = (start + pageSize).clamp(0, totalItems);
      final pageItems = items.sublist(start, end);

      return Right(
        StaffListData(
          items: pageItems,
          totalItems: totalItems,
          pageIndex: pageIndex,
          pageSize: pageSize,
          totalPages: totalPages,
          firstPage: 1,
          lastPage: totalPages,
          previousPage: pageIndex > 1 ? pageIndex - 1 : null,
          nextPage: pageIndex < totalPages ? pageIndex + 1 : null,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load staff list.'));
    }
  }

  @override
  Future<Either<Failure, StaffModel>> addStaff(AddStaffRequest request) async {
    try {
      // NOTE: this only stores the staff record. It does NOT create a
      // Firebase Auth login for them (username/password/rolesId are
      // saved as plain data, not used to provision an account). Staff
      // won't be able to sign in from this alone yet — see repo-level
      // comment for what's needed to close this gap.
      final docRef = await _staff.add(request.toJson());
      final doc = await docRef.get();
      return Right(StaffModel.fromJson({...doc.data()!, 'id': doc.id}));
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to add staff.'));
    }
  }

  @override
  Future<Either<Failure, StaffModel?>> getStaffById(
    String staffId, {
    int pageSize = 100,
  }) async {
    try {
      final doc = await _staff.doc(staffId).get();
      if (!doc.exists) return const Right(null);
      return Right(StaffModel.fromJson({...doc.data()!, 'id': doc.id}));
    } on FirebaseException catch (e) {
      return Left(mapFirebaseExceptionToFailure(e));
    } catch (_) {
      return const Left(UnknownFailure('Failed to load staff.'));
    }
  }
}
