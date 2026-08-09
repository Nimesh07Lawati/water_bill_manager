import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/network/api_client.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/add_staff_request.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_list_data.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart'; // update path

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
  /// [StaffModel]. There's no dedicated get-by-id endpoint yet, so this
  /// pulls a page of staff and matches locally — replace with a real
  /// backend call if your staff list can exceed [pageSize].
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

class StaffRepositoryImpl implements StaffRepository {
  final ApiClient _apiClient;
  const StaffRepositoryImpl(this._apiClient);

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
