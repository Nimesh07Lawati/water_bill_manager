import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_list_model.dart'; // update path

class MeterReadingListState {
  const MeterReadingListState({
    required this.items,
    required this.pageIndex,
    required this.totalPages,
    required this.totalItems,
    this.isLoadingMore = false,
  });

  final List<MeterReadingItem> items;
  final int pageIndex;
  final int totalPages;
  final int totalItems;
  final bool isLoadingMore;

  bool get hasMore => pageIndex < totalPages;

  MeterReadingListState copyWith({
    List<MeterReadingItem>? items,
    int? pageIndex,
    int? totalPages,
    int? totalItems,
    bool? isLoadingMore,
  }) {
    return MeterReadingListState(
      items: items ?? this.items,
      pageIndex: pageIndex ?? this.pageIndex,
      totalPages: totalPages ?? this.totalPages,
      totalItems: totalItems ?? this.totalItems,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}
