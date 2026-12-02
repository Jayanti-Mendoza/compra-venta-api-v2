import '../models/shipping_address_model.dart';
import '../providers/shipping_address_provider.dart';

class ShippingAddressRepository {
  final ShippingAddressProvider _provider = ShippingAddressProvider();

  Future<List<ShippingAddressModel>> getAddresses() async {
    final response = await _provider.getAddresses();

    final data = response is Map && response['data'] is Map
        ? Map<String, dynamic>.from(response['data'])
        : <String, dynamic>{};

    final addresses = data['addresses'] is List
        ? data['addresses'] as List
        : <dynamic>[];

    return addresses
        .map(
          (item) =>
              ShippingAddressModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  Future<ShippingAddressModel> createAddress({
    required String address,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) async {
    final response = await _provider.createAddress(
      address: address,
      city: city,
      state: state,
      zipCode: zipCode,
      country: country,
    );

    return ShippingAddressModel.fromJson(_extractAddress(response));
  }

  Future<ShippingAddressModel> updateAddress({
    required int id,
    required String address,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) async {
    final response = await _provider.updateAddress(
      id: id,
      address: address,
      city: city,
      state: state,
      zipCode: zipCode,
      country: country,
    );

    return ShippingAddressModel.fromJson(_extractAddress(response));
  }

  Future<void> deleteAddress(int id) async {
    await _provider.deleteAddress(id);
  }

  Map<String, dynamic> _extractAddress(dynamic response) {
    if (response is Map &&
        response['data'] is Map &&
        response['data']['address'] is Map) {
      return Map<String, dynamic>.from(response['data']['address']);
    }

    return {};
  }
}
