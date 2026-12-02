import 'product_model.dart';
import 'review_model.dart';

class EligibleReviewProductModel {
  final ProductModel product;
  final bool hasMyReview;
  final ReviewModel? myReview;

  EligibleReviewProductModel({
    required this.product,
    required this.hasMyReview,
    this.myReview,
  });

  factory EligibleReviewProductModel.fromJson(Map<String, dynamic> json) {
    return EligibleReviewProductModel(
      product: ProductModel.fromJson(json),
      hasMyReview: json['has_my_review'] == true,
      myReview: json['my_review'] != null
          ? ReviewModel.fromJson(
              Map<String, dynamic>.from(json['my_review']),
            )
          : null,
    );
  }
}