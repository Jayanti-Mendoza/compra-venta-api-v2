import 'product_model.dart';

class WishlistModel {
  final int? id;
  final int? userId;
  final int? productId;
  final ProductModel? product;

  WishlistModel({
    this.id,
    this.userId,
    this.productId,
    this.product,
  });

  factory WishlistModel.fromJson(Map<String, dynamic> json) {
    return WishlistModel(
      id: json['id'],
      userId: json['user_id'],
      productId: json['product_id'],
      product: json['product'] != null
          ? ProductModel.fromJson(
              Map<String, dynamic>.from(json['product']),
            )
          : null,
    );
  }
}