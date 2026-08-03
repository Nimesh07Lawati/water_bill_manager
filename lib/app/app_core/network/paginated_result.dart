// lib/app/app_core/network/paginated_result.dart

class PaginatedResult<T> {
  const PaginatedResult({
    required this.items,
    required this.totalItems,
    required this.pageIndex,
    required this.pageSize,
    required this.totalPages,
  });

  factory PaginatedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PaginatedResult(
      items: (json['Items'] as List)
          .map((e) => fromJsonT(e as Map<String, dynamic>))
          .toList(),
      totalItems: json['TotalItems'] as int,
      pageIndex: json['PageIndex'] as int,
      pageSize: json['pageSize'] as int,
      totalPages: json['TotalPages'] as int,
    );
  }

  final List<T> items;
  final int totalItems;
  final int pageIndex;
  final int pageSize;
  final int totalPages;
}
