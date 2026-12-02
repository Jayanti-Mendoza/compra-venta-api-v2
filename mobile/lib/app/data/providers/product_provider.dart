import 'package:get/get.dart';

import '../../services/http_service.dart';

class ProductProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getFeaturedProducts({int limit = 10}) {
    return _httpService.get('/products/featured', query: {'limit': limit});
  }

  Future<dynamic> getProducts({
    String? search,
    int? categoryId,
    int? brandId,
    double? minPrice,
    double? maxPrice,
    String? sort,
    int page = 1,
    int perPage = 12,
  }) {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};

    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    if (categoryId != null) {
      query['category_id'] = categoryId;
    }

    if (brandId != null) {
      query['brand_id'] = brandId;
    }

    if (minPrice != null) {
      query['min_price'] = minPrice;
    }

    if (maxPrice != null) {
      query['max_price'] = maxPrice;
    }

    if (sort != null && sort.trim().isNotEmpty) {
      query['sort'] = sort;
    }

    return _httpService.get('/products', query: query);
  }

  Future<dynamic> getProductDetail(String slug) {
    return _httpService.get('/products/$slug');
  }

  Future<dynamic> getProductReviews(int productId) {
    return _httpService.get('/products/$productId/reviews');
  }
}
