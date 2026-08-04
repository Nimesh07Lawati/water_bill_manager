// lib/app/comitee/features/roles/presentation/role_notifier.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/paginated_result.dart';
import 'package:water_bill_manager/app/roles/data/role_model.dart';
import 'package:water_bill_manager/app/roles/data/role_repository.dart';

class RoleNotifier extends AsyncNotifier<PaginatedResult<RoleModel>> {
  @override
  Future<PaginatedResult<RoleModel>> build() => _fetch();

  Future<PaginatedResult<RoleModel>> _fetch() async {
    final repo = ref.read(roleRepositoryProvider);
    final result = await repo.getAllRoles();
    return result.fold((failure) => throw failure, (data) => data);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetch);
  }
}

final roleNotifierProvider =
    AsyncNotifierProvider<RoleNotifier, PaginatedResult<RoleModel>>(
      RoleNotifier.new,
    );
