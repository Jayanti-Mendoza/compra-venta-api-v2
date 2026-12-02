import 'package:get/get.dart';

import '../../services/http_service.dart';

class ProfileProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> getProfile() {
    return _httpService.get('/profile');
  }

  Future<dynamic> updateProfile({
    required String name,
    String? phone,
    String? address,
  }) {
    return _httpService.put(
      '/profile',
      body: {'name': name, 'phone': phone, 'address': address},
    );
  }

  Future<dynamic> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return _httpService.put(
      '/profile/password',
      body: {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }
}
