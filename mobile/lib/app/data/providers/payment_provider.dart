import 'package:get/get.dart';

import '../../services/http_service.dart';

class PaymentProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> createPayPalPayment({
    required int orderId,
  }) {
    return _httpService.post(
      '/payments/paypal/create/$orderId',
    );
  }
}