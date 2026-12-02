import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';

class SplashController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  @override
  void onReady() {
    super.onReady();
    _validateSession();
  }

  Future<void> _validateSession() async {
    try {
      debugPrint('[SplashController] Validando sesión...');

      await Future.delayed(const Duration(seconds: 1));

      await _authService.checkSession();

      debugPrint('[SplashController] Redirigiendo a Home');

      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      debugPrint('[SplashController] Error: $e');

      Get.offAllNamed(AppRoutes.home);
    }
  }
}
