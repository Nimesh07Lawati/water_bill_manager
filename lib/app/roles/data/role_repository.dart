// lib/app/comitee/features/roles/data/role_repository.dart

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
  RoleRepositoryImpl(this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<Either<Failure, PaginatedResult<RoleModel>>> getAllRoles() {
    return _apiClient.get<PaginatedResult<RoleModel>>(
      ApiConstants.allRoles, // add this key to ApiConstants
      // NOTE: no 'Data' envelope on this endpoint — parse the response
      // body directly, unlike every other list endpoint so far.
      parser: (data) =>
          PaginatedResult.fromJson(data as JsonMap, RoleModel.fromJson),
    );
  }
}
