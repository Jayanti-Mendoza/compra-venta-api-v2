import 'product_model.dart';

class CartItemModel {
  final int? id;
  final int? userId;
  final int? productId;
  final int quantity;
  final double price;
  final double subTotal;
  final ProductModel? product;

  CartItemModel({
    this.id,
    this.userId,
    this.productId,
    required this.quantity,
    required this.price,
    required this.subTotal,
    this.product,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'],
      userId: json['user_id'],
      productId: json['product_id'],
      quantity: int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      subTotal: double.tryParse(json['sub_total']?.toString() ?? '0') ?? 0,
      product: json['product'] != null
          ? ProductModel.fromJson(Map<String, dynamic>.from(json['product']))
          : null,
    );
  }
}
