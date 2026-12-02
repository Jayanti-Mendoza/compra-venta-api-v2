import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';

class AuthHelper {
  static bool ensureLoggedIn({
    String message = 'Debes iniciar sesión para continuar.',
    String redirectRoute = AppRoutes.home,
    Map<String, dynamic>? redirectArguments,
  }) {
    final authService = Get.find<AuthService>();

    if (authService.isLoggedIn.value) {
      return true;
    }

    Get.snackbar(
      'Inicia sesión',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );

    Get.toNamed(
      AppRoutes.login,
      arguments: {
        'redirect_route': redirectRoute,
        'redirect_arguments': redirectArguments,
      },
    );

    return false;
  }
}