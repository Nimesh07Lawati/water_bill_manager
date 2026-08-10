import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';

class HouseholdListState {
  const HouseholdListState({
    required this.items,
    required this.pageIndex,
    required this.totalPages,
    required this.totalItems,
    this.isLoadingMore = false,
  });

  final List<HouseholdItem> items;
  final int pageIndex;
  final int totalPages;
  final int totalItems;
  final bool isLoadingMore;

  bool get hasMore => pageIndex < totalPages;

  HouseholdListState copyWith({
    List<HouseholdItem>? items,
    int? pageIndex,
    int? totalPages,
    int? totalItems,
    bool? isLoadingMore,
  }) {
    return HouseholdListState(
      items: items ?? this.items,
      pageIndex: pageIndex ?? this.pageIndex,
      totalPages: totalPages ?? this.totalPages,
      totalItems: totalItems ?? this.totalItems,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}
