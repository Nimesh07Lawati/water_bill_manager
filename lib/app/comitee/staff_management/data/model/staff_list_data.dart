import 'staff_model.dart'; // update path to match your project structure

class StaffListData {
  final List<StaffModel> items;
  final int totalItems;
  final int pageIndex;
  final int pageSize;
  final int totalPages;
  final int firstPage;
  final int lastPage;
  final int? previousPage;
  final int? nextPage;

  const StaffListData({
    required this.items,
    required this.totalItems,
    required this.pageIndex,
    required this.pageSize,
    required this.totalPages,
    required this.firstPage,
    required this.lastPage,
    this.previousPage,
    this.nextPage,
  });

  bool get hasNextPage => nextPage != null;
  bool get hasPreviousPage => previousPage != null;

  factory StaffListData.fromJson(Map<String, dynamic> json) {
    return StaffListData(
      items: (json['Items'] as List<dynamic>? ?? [])
          .map((e) => StaffModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalItems: json['TotalItems'] as int? ?? 0,
      pageIndex: json['PageIndex'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 0,
      totalPages: json['TotalPages'] as int? ?? 1,
      firstPage: json['FirstPage'] as int? ?? 1,
      lastPage: json['LastPage'] as int? ?? 1,
      previousPage: json['PreviousPage'] as int?,
      nextPage: json['NextPage'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Items': items.map((e) => e.toJson()).toList(),
      'TotalItems': totalItems,
      'PageIndex': pageIndex,
      'pageSize': pageSize,
      'TotalPages': totalPages,
      'FirstPage': firstPage,
      'LastPage': lastPage,
      'PreviousPage': previousPage,
      'NextPage': nextPage,
    };
  }
}
