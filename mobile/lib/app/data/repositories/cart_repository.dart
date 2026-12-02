import '../models/cart_item_model.dart';
import '../models/cart_response_model.dart';
import '../models/cart_summary_model.dart';
import '../providers/cart_provider.dart';

class CartRepository {
  final CartProvider _cartProvider = CartProvider();

  Future<CartResponseModel> getCart() async {
    final response = await _cartProvider.getCart();

    return CartResponseModel.fromJson(response);
  }

  Future<CartItemModel> addToCart({
    required int productId,
    required int quantity,
  }) async {
    final response = await _cartProvider.addToCart(
      productId: productId,
      quantity: quantity,
    );

    final item = _extractItem(response);

    return CartItemModel.fromJson(item);
  }

  Future<CartItemModel> updateCartItem({
    required int cartItemId,
    required int quantity,
  }) async {
    final response = await _cartProvider.updateCartItem(
      cartItemId: cartItemId,
      quantity: quantity,
    );

    final item = _extractItem(response);

    return CartItemModel.fromJson(item);
  }

  Future<void> removeCartItem({
    required int cartItemId,
  }) async {
    await _cartProvider.removeCartItem(
      cartItemId: cartItemId,
    );
  }

  Future<void> clearCart() async {
    await _cartProvider.clearCart();
  }

  Future<CartSummaryModel> getSummary() async {
    final response = await _cartProvider.getSummary();

    if (response is Map &&
        response['data'] is Map &&
        response['data']['summary'] is Map) {
      return CartSummaryModel.fromJson(
        Map<String, dynamic>.from(response['data']['summary']),
      );
    }

    return CartSummaryModel.empty();
  }

  Map<String, dynamic> _extractItem(dynamic response) {
    if (response is Map &&
        response['data'] is Map &&
        response['data']['item'] is Map) {
      return Map<String, dynamic>.from(response['data']['item']);
    }

    return {};
  }
}