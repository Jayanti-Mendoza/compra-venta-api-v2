import 'order_item_model.dart';
import 'payment_model.dart';
import 'shipping_address_model.dart';

class OrderModel {
  final int? id;
  final int? userId;
  final int? userAddressId;
  final double totalPrice;
  final String? status;
  final String? createdAt;
  final PaymentModel? latestPayment;
  final PaymentModel? payment;
  final ShippingAddressModel? shippingAddress;
  final List<OrderItemModel> items;

  OrderModel({
    this.id,
    this.userId,
    this.userAddressId,
    required this.totalPrice,
    this.status,
    this.createdAt,
    this.latestPayment,
    this.payment,
    this.shippingAddress,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] is List
        ? json['items'] as List
        : json['order_items'] is List
        ? json['order_items'] as List
        : <dynamic>[];

    return OrderModel(
      id: json['id'],
      userId: json['user_id'],
      userAddressId: json['user_address_id'],
      totalPrice: double.tryParse(json['total_price']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString(),
      createdAt: json['created_at']?.toString(),
      latestPayment: json['latest_payment'] != null
          ? PaymentModel.fromJson(
              Map<String, dynamic>.from(json['latest_payment']),
            )
          : null,
      payment: json['payment'] != null
          ? PaymentModel.fromJson(Map<String, dynamic>.from(json['payment']))
          : null,
      shippingAddress: json['shipping_address'] != null
          ? ShippingAddressModel.fromJson(
              Map<String, dynamic>.from(json['shipping_address']),
            )
          : null,
      items: itemsJson
          .map(
            (item) => OrderItemModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}
