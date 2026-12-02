import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../models/review_model.dart';
import '../providers/product_provider.dart';
import '../models/paginated_products_model.dart';

class ProductRepository {
  final ProductProvider _productProvider = ProductProvider();

  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    final response = await _productProvider.getFeaturedProducts(limit: limit);

    debugPrint('[ProductRepository] Featured response: $response');

    final data = _extractProductsList(response);

    return data
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<ProductModel>> getProducts({
    String? search,
    int? categoryId,
    int? brandId,
    double? minPrice,
    double? maxPrice,
    String? sort,
    int page = 1,
    int perPage = 12,
  }) async {
    final response = await _productProvider.getProducts(
      search: search,
      categoryId: categoryId,
      brandId: brandId,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sort: sort,
      page: page,
      perPage: perPage,
    );

    debugPrint('[ProductRepository] Products response: $response');

    final data = _extractProductsList(response);

    return data
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<ProductModel> getProductDetail(String slug) async {
    final response = await _productProvider.getProductDetail(slug);

    debugPrint('[ProductRepository] Product detail response: $response');

    final productData = _extractProductDetail(response);

    return ProductModel.fromJson(productData);
  }

  Future<List<ReviewModel>> getProductReviews(int productId) async {
    final response = await _productProvider.getProductReviews(productId);

    debugPrint('[ProductRepository] Reviews response: $response');

    final data = _extractReviewsList(response);

    return data
        .map((item) => ReviewModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  List<dynamic> _extractProductsList(dynamic response) {
    if (response is Map &&
        response['data'] is Map &&
        response['data']['products'] is Map &&
        response['data']['products']['data'] is List) {
      return response['data']['products']['data'];
    }

    if (response is Map &&
        response['data'] is Map &&
        response['data']['products'] is List) {
      return response['data']['products'];
    }

    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    if (response is Map &&
        response['data'] is Map &&
        response['data']['data'] is List) {
      return response['data']['data'];
    }

    if (response is List) {
      return response;
    }

    return [];
  }

  Map<String, dynamic> _extractProductDetail(dynamic response) {
    if (response is Map &&
        response['data'] is Map &&
        response['data']['product'] is Map) {
      return Map<String, dynamic>.from(response['data']['product']);
    }

    if (response is Map && response['data'] is Map) {
      return Map<String, dynamic>.from(response['data']);
    }

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }

    return {};
  }

  List<dynamic> _extractReviewsList(dynamic response) {
    if (response is Map &&
        response['data'] is Map &&
        response['data']['reviews'] is Map &&
        response['data']['reviews']['data'] is List) {
      return response['data']['reviews']['data'];
    }

    if (response is Map &&
        response['data'] is Map &&
        response['data']['reviews'] is List) {
      return response['data']['reviews'];
    }

    if (response is Map &&
        response['data'] is Map &&
        response['data']['data'] is List) {
      return response['data']['data'];
    }

    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    if (response is List) {
      return response;
    }

    return [];
  }

  Future<PaginatedProductsModel> getProductsPaginated({
    String? search,
    int? categoryId,
    int? brandId,
    double? minPrice,
    double? maxPrice,
    String? sort,
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _productProvider.getProducts(
      search: search,
      categoryId: categoryId,
      brandId: brandId,
      minPrice: minPrice,
      maxPrice: maxPrice,
      sort: sort,
      page: page,
      perPage: perPage,
    );

    return PaginatedProductsModel.fromResponse(response);
  }

}
