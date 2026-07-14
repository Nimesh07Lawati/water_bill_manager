import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/employee/data/repo/meter_reading_repo.dart';
import 'package:water_bill_manager/app/employee/presentation/notifiers/meter_reading_list_state.dart';

const _pageSize = 20;

final meterReadingListProvider =
    AsyncNotifierProvider<MeterReadingListNotifier, MeterReadingListState>(
      MeterReadingListNotifier.new,
    );

class MeterReadingListNotifier extends AsyncNotifier<MeterReadingListState> {
  @override
  Future<MeterReadingListState> build() async {
    return _fetchPage(1);
  }

  Future<MeterReadingListState> _fetchPage(
    int page, {
    String? search,
    String? householdId,
  }) async {
    final repo = ref.read(meterReadingRepositoryProvider);
    final result = await repo.getMeterReadingList(
      pageIndex: page,
      pageSize: _pageSize,
      search: search,
      householdId: householdId,
    );

    return result.fold(
      (failure) => throw failure,
      (data) => MeterReadingListState(
        items: data.items,
        pageIndex: data.pageIndex,
        totalPages: data.totalPages,
        totalItems: data.totalItems,
      ),
    );
  }

  /// Pull-to-refresh — resets to page 1.
  Future<void> refresh({String? search, String? householdId}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _fetchPage(1, search: search, householdId: householdId),
    );
  }

  /// Infinite scroll — appends the next page to the existing list.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncValue.data(current.copyWith(isLoadingMore: true));

    final repo = ref.read(meterReadingRepositoryProvider);
    final result = await repo.getMeterReadingList(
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
