import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart'; // update path

class StaffListState {
  final List<StaffModel> items;
  final int pageIndex;
  final int totalPages;
  final int totalItems;
  final bool isLoadingMore;

  const StaffListState({
    required this.items,
    required this.pageIndex,
    required this.totalPages,
    required this.totalItems,
    this.isLoadingMore = false,
  });

  bool get hasMore => pageIndex < totalPages;

  factory StaffListState.initial() => const StaffListState(
    items: [],
    pageIndex: 0,
    totalPages: 1,
    totalItems: 0,
  );

  StaffListState copyWith({
    List<StaffModel>? items,
    int? pageIndex,
    int? totalPages,
    int? totalItems,
    bool? isLoadingMore,
  }) {
    return StaffListState(
      items: items ?? this.items,
      pageIndex: pageIndex ?? this.pageIndex,
      totalPages: totalPages ?? this.totalPages,
      totalItems: totalItems ?? this.totalItems,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}
