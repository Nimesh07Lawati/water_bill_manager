import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart'; // update path
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/data_source/staff_repo.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/presentation/providers/staff_list_state.dart'; // update path

const _pageSize = 20;

final staffListProvider =
    AsyncNotifierProvider<StaffListNotifier, StaffListState>(
      StaffListNotifier.new,
    );

class StaffListNotifier extends AsyncNotifier<StaffListState> {
  @override
  Future<StaffListState> build() async {
    return _fetchPage(1);
  }

  Future<StaffListState> _fetchPage(int page) async {
    final repo = ref.read(staffRepositoryProvider);
    final result = await repo.getStaffList(
      pageIndex: page,
      pageSize: _pageSize,
    );

    return result.fold(
      (failure) => throw failure,
      (data) => StaffListState(
        items: data.items,
        pageIndex: data.pageIndex,
        totalPages: data.totalPages,
        totalItems: data.totalItems,
      ),
    );
  }

  /// Pull-to-refresh — resets to page 1.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchPage(1));
  }

  /// Infinite scroll — appends the next page to the existing list.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncValue.data(current.copyWith(isLoadingMore: true));

    final repo = ref.read(staffRepositoryProvider);
    final result = await repo.getStaffList(
      pageIndex: current.pageIndex + 1,
      pageSize: _pageSize,
    );

    result.fold(
      (failure) {
        // Keep existing items, just stop the loading spinner.
        // Surface the error via a side-effect if you want a snackbar here.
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
