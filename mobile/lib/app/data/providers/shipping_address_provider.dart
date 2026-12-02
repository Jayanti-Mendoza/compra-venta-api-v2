import 'package:get/get.dart';

import '../../services/http_service.dart';

class ShippingAddressProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getAddresses() {
    return _httpService.get('/shipping-addresses');
  }

  Future<dynamic> createAddress({
    required String address,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) {
    return _httpService.post(
      '/shipping-addresses',
      body: {
        'address': address,
        'city': city,
        'state': state,
        'zip_code': zipCode,
        'country': country,
      },
    );
  }

  Future<dynamic> updateAddress({
    required int id,
    required String address,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) {
    return _httpService.put(
      '/shipping-addresses/$id',
      body: {
        'address': address,
        'city': city,
        'state': state,
        'zip_code': zipCode,
        'country': country,
      },
    );
  }

  Future<dynamic> deleteAddress(int id) {
    return _httpService.delete('/shipping-addresses/$id');
  }
}
