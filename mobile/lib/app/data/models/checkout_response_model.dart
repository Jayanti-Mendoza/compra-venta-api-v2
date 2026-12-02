import 'cart_item_model.dart';
import 'cart_summary_model.dart';
import 'shipping_address_model.dart';

class CheckoutResponseModel {
  final List<CartItemModel> cartItems;
  final ShippingAddressModel? shippingAddress;
  final CartSummaryModel summary;

  CheckoutResponseModel({
    required this.cartItems,
    this.shippingAddress,
    required this.summary,
  });

  factory CheckoutResponseModel.fromJson(dynamic response) {
    final data = response is Map && response['data'] is Map
        ? Map<String, dynamic>.from(response['data'])
        : <String, dynamic>{};

    final itemsJson = data['cart_items'] is List
        ? data['cart_items'] as List
        : <dynamic>[];

    final addressJson = data['shipping_address'] is Map
        ? Map<String, dynamic>.from(data['shipping_address'])
        : null;

    final summaryJson = data['summary'] is Map
        ? Map<String, dynamic>.from(data['summary'])
        : <String, dynamic>{};

    return CheckoutResponseModel(
      cartItems: itemsJson
          .map(
            (item) => CartItemModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      shippingAddress: addressJson == null
          ? null
          : ShippingAddressModel.fromJson(addressJson),
      summary: CartSummaryModel.fromJson(summaryJson),
    );
  }
}
