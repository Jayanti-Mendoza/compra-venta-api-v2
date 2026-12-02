import 'product_model.dart';

class OrderItemModel {
  final int? id;
  final int? orderId;
  final int? productId;
  final int quantity;
  final double price;
  final double subtotal;
  final ProductModel? product;

  OrderItemModel({
    this.id,
    this.orderId,
    this.productId,
    required this.quantity,
    required this.price,
    required this.subtotal,
    this.product,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'],
      orderId: json['order_id'],
      productId: json['product_id'],
      quantity: int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '0') ?? 0,
      product: json['product'] != null
          ? ProductModel.fromJson(Map<String, dynamic>.from(json['product']))
          : null,
    );
  }
}
