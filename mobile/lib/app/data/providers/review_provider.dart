import 'package:get/get.dart';

import '../../services/http_service.dart';

class ReviewProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getMyReviews({int page = 1, int perPage = 50, int? rating}) {
    final query = <String, dynamic>{'page': page, 'per_page': perPage};

    if (rating != null) {
      query['rating'] = rating;
    }

    return _httpService.get('/reviews/my', query: query);
  }

  Future<dynamic> getEligibleProducts({
    bool withoutReview = false,
    int page = 1,
    int perPage = 50,
  }) {
    return _httpService.get(
      '/reviews/eligible-products',
      query: {
        'page': page,
        'per_page': perPage,
        'without_review': withoutReview ? 1 : 0,
      },
    );
  }

  Future<dynamic> getReview(int id) {
    return _httpService.get('/reviews/$id');
  }

  Future<dynamic> createReview({
    required int productId,
    required int rating,
    String? comment,
  }) {
    return _httpService.post(
      '/products/$productId/reviews',
      body: {'rating': rating, 'comment': comment},
    );
  }

  Future<dynamic> updateReview({
    required int id,
    required int rating,
    String? comment,
  }) {
    return _httpService.put(
      '/reviews/$id',
      body: {'rating': rating, 'comment': comment},
    );
  }

  Future<dynamic> deleteReview(int id) {
    return _httpService.delete('/reviews/$id');
  }
}
