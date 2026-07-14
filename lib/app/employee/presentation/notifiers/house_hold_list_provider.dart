import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart'; // update path // update path
import 'package:water_bill_manager/app/employee/data/repo/household_repo.dart';
import 'package:water_bill_manager/app/employee/presentation/notifiers/house_hold_list_state.dart';

const _pageSize = 20;

final householdListProvider =
    AsyncNotifierProvider<HouseholdListNotifier, HouseholdListState>(
      HouseholdListNotifier.new,
    );

class HouseholdListNotifier extends AsyncNotifier<HouseholdListState> {
  @override
  Future<HouseholdListState> build() async {
    return _fetchPage(1);
  }

  Future<HouseholdListState> _fetchPage(int page, {String? search}) async {
    final repo = ref.read(householdRepositoryProvider);
    final result = await repo.getHouseholdList(
      pageIndex: page,
      pageSize: _pageSize,
      search: search,
    );

    return result.fold(
      (failure) => throw failure,
      (data) => HouseholdListState(
        items: data.items,
        pageIndex: data.pageIndex,
        totalPages: data.totalPages,
        totalItems: data.totalItems,
      ),
    );
  }

  /// Pull-to-refresh — resets to page 1.
  Future<void> refresh({String? search}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchPage(1, search: search));
  }

  /// Infinite scroll — appends the next page to the existing list.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncValue.data(current.copyWith(isLoadingMore: true));

    final repo = ref.read(householdRepositoryProvider);
    final result = await repo.getHouseholdList(
      pageIndex: current.pageIndex + 1,
      pageSize: _pageSize,
    );

    result.fold(
      (failure) {
        // Keep existing items, just stop the loading spinner.
        state = AsyncValue.data(current.copyWith(isLoadingMore: false));
      },
      (data) {
        state = AsyncValue.data(
          current.copyWith(
            items: [...current.items, ...data.items],
            pageIndex: data.pageIndex,
            totalPages: data.totalPages,
            totalItems: data.totalItems,
            isLoadingMore: false,
          ),
        );
      },
    );
  }
}

/// Exposes the current Failure message when the whole list errors out,
/// for convenience in the UI's error state.
extension FailureMessage on Failure {
  String get displayMessage => message;
}
