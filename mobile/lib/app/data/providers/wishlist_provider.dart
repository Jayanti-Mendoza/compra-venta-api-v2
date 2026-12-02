import 'package:get/get.dart';

import '../../services/http_service.dart';

class WishlistProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getWishlist() {
    return _httpService.get('/wishlist');
  }

  Future<dynamic> toggleWishlist({
    required int productId,
  }) {
    return _httpService.post(
      '/wishlist/toggle',
      body: {
        'product_id': productId,
      },
    );
  }

  Future<dynamic> removeFromWishlist({
    required int productId,
  }) {
    return _httpService.delete('/wishlist/$productId');
  }
}