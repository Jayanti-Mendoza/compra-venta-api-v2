import 'package:get/get.dart';

import '../../services/http_service.dart';

class CheckoutProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getCheckout({
    int? shippingAddressId,
  }) {
    final query = <String, dynamic>{};

    if (shippingAddressId != null) {
      query['shipping_address_id'] = shippingAddressId;
    }

    return _httpService.get(
      '/checkout',
      query: query,
    );
  }

  Future<dynamic> placeOrder({
    required int shippingAddressId,
    required List<int> cartItemIds,
  }) {
    return _httpService.post(
      '/checkout/place-order',
      body: {
        'shipping_address_id': shippingAddressId,
        'payment_method': 'paypal',
        'cart_item_ids': cartItemIds,
      },
    );
  }
}