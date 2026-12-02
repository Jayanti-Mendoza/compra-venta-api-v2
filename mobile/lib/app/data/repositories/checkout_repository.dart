import '../models/checkout_response_model.dart';
import '../models/place_order_response_model.dart';
import '../providers/checkout_provider.dart';

class CheckoutRepository {
  final CheckoutProvider _checkoutProvider = CheckoutProvider();

  Future<CheckoutResponseModel> getCheckout({int? shippingAddressId}) async {
    final response = await _checkoutProvider.getCheckout(
      shippingAddressId: shippingAddressId,
    );

    return CheckoutResponseModel.fromJson(response);
  }

  Future<PlaceOrderResponseModel> placeOrder({
    required int shippingAddressId,
    required List<int> cartItemIds,
  }) async {
    final response = await _checkoutProvider.placeOrder(
      shippingAddressId: shippingAddressId,
      cartItemIds: cartItemIds,
    );

    return PlaceOrderResponseModel.fromJson(response);
  }
}
