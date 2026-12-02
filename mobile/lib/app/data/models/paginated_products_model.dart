import 'product_model.dart';

class PaginatedProductsModel {
  final List<ProductModel> products;
  final int currentPage;
  final int lastPage;
  final int total;

  PaginatedProductsModel({
    required this.products,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;

  factory PaginatedProductsModel.fromResponse(dynamic response) {
    Map<String, dynamic> productsPagination = {};

    if (response is Map &&
        response['data'] is Map &&
        response['data']['products'] is Map) {
      productsPagination = Map<String, dynamic>.from(
        response['data']['products'],
      );
    } else if (response is Map && response['data'] is Map) {
      productsPagination = Map<String, dynamic>.from(response['data']);
    }

    final list = productsPagination['data'] is List
        ? productsPagination['data'] as List
        : <dynamic>[];

    return PaginatedProductsModel(
      products: list
          .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      currentPage:
          int.tryParse(productsPagination['current_page']?.toString() ?? '1') ??
          1,
      lastPage:
          int.tryParse(productsPagination['last_page']?.toString() ?? '1') ?? 1,
      total: int.tryParse(productsPagination['total']?.toString() ?? '0') ?? 0,
    );
  }
}
