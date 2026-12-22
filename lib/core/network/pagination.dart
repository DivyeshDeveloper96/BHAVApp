/// Centralized pagination metadata extracted from API responses.
/// Works with Strapi pagination format:
/// ```json
/// { "meta": { "pagination": { "page": 1, "pageSize": 12, "pageCount": 5, "total": 56 } } }
/// ```
class PaginationMeta {
  final int page;
  final int pageSize;
  final int pageCount;
  final int total;

  const PaginationMeta({
    required this.page,
    required this.pageSize,
    required this.pageCount,
    required this.total,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 12,
      pageCount: json['pageCount'] as int? ?? 1,
      total: json['total'] as int? ?? 0,
    );
  }

  /// Whether more pages are available after the current page
  bool get hasMore => page < pageCount;

  /// Next page number (returns current page if already on last)
  int get nextPage => hasMore ? page + 1 : page;

  /// Empty/default pagination (used when API doesn't return pagination info)
  static const PaginationMeta empty = PaginationMeta(
    page: 1,
    pageSize: 12,
    pageCount: 1,
    total: 0,
  );

  @override
  String toString() =>
      'PaginationMeta(page: $page, pageSize: $pageSize, pageCount: $pageCount, total: $total)';
}
