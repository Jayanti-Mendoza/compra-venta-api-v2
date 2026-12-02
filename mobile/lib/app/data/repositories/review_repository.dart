import '../models/eligible_review_product_model.dart';
import '../models/review_model.dart';
import '../providers/review_provider.dart';

class ReviewRepository {
  final ReviewProvider _provider = ReviewProvider();

  Future<List<ReviewModel>> getMyReviews({
    int page = 1,
    int perPage = 50,
    int? rating,
  }) async {
    final response = await _provider.getMyReviews(
      page: page,
      perPage: perPage,
      rating: rating,
    );

    final data = _extractPaginatedList(response, 'reviews');

    return data
        .map((item) => ReviewModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<EligibleReviewProductModel>> getEligibleProducts({
    bool withoutReview = false,
    int page = 1,
    int perPage = 50,
  }) async {
    final response = await _provider.getEligibleProducts(
      withoutReview: withoutReview,
      page: page,
      perPage: perPage,
    );

    final data = _extractPaginatedList(response, 'products');

    return data
        .map(
          (item) => EligibleReviewProductModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<ReviewModel> createReview({
    required int productId,
    required int rating,
    String? comment,
  }) async {
    final response = await _provider.createReview(
      productId: productId,
      rating: rating,
      comment: comment,
    );

    return ReviewModel.fromJson(_extractReview(response));
  }

  Future<ReviewModel> updateReview({
    required int id,
    required int rating,
    String? comment,
  }) async {
    final response = await _provider.updateReview(
      id: id,
      rating: rating,
      comment: comment,
    );

    return ReviewModel.fromJson(_extractReview(response));
  }

  Future<void> deleteReview(int id) async {
    await _provider.deleteReview(id);
  }

  List<dynamic> _extractPaginatedList(dynamic response, String key) {
    if (response is Map &&
        response['data'] is Map &&
        response['data'][key] is Map &&
        response['data'][key]['data'] is List) {
      return response['data'][key]['data'];
    }

    if (response is Map &&
        response['data'] is Map &&
        response['data'][key] is List) {
      return response['data'][key];
    }

    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    if (response is List) {
      return response;
    }

    return [];
  }

  Map<String, dynamic> _extractReview(dynamic response) {
    if (response is Map &&
        response['data'] is Map &&
        response['data']['review'] is Map) {
      return Map<String, dynamic>.from(response['data']['review']);
    }

    return {};
  }
}
