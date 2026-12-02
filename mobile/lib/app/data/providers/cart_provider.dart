import 'package:get/get.dart';

import '../../services/http_service.dart';

class CartProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getCart() {
    return _httpService.get('/cart');
  }

  Future<dynamic> addToCart({
    required int productId,
    required int quantity,
  }) {
    return _httpService.post(
      '/cart',
      body: {
        'product_id': productId,
        'quantity': quantity,
      },
    );
  }

  Future<dynamic> updateCartItem({
    required int cartItemId,
    required int quantity,
  }) {
    return _httpService.put(
      '/cart/$cartItemId',
      body: {
        'quantity': quantity,
      },
    );
  }

  Future<dynamic> removeCartItem({
    required int cartItemId,
  }) {
    return _httpService.delete('/cart/$cartItemId');
  }

  Future<dynamic> clearCart() {
    return _httpService.delete('/cart/clear');
  }

  Future<dynamic> getSummary() {
    return _httpService.get('/cart/summary');
  }
}