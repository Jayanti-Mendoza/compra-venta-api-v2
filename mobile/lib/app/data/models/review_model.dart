import 'product_model.dart';

class ReviewModel {
  final int? id;
  final int? userId;
  final int? productId;
  final int rating;
  final String? comment;
  final String? userName;
  final String? createdAt;
  final ProductModel? product;

  ReviewModel({
    this.id,
    this.userId,
    this.productId,
    required this.rating,
    this.comment,
    this.userName,
    this.createdAt,
    this.product,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      userId: json['user_id'],
      productId: json['product_id'],
      rating: int.tryParse(json['rating']?.toString() ?? '0') ?? 0,
      comment: json['comment']?.toString(),
      userName: json['user'] != null
          ? json['user']['name']?.toString()
          : json['user_name']?.toString(),
      createdAt: json['created_at']?.toString(),
      product: json['product'] != null
          ? ProductModel.fromJson(
              Map<String, dynamic>.from(json['product']),
            )
          : null,
    );
  }
}