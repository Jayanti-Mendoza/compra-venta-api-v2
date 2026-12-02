import 'package:get/get.dart';

import '../../services/http_service.dart';

class AuthProvider {
  HttpService get _httpService => Get.find<HttpService>();

  Future<dynamic> login({
    required String email,
    required String password,
  }) {
    return _httpService.post(
      '/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );
  }

  Future<dynamic> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
    String? address,
  }) {
    return _httpService.post(
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'phone': phone,
        'address': address,
      },
    );
  }

  Future<dynamic> me() {
    return _httpService.get('/auth/me');
  }

  Future<dynamic> logout() {
    return _httpService.post('/auth/logout');
  }
}