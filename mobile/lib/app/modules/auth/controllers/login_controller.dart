import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';

class LoginController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();
  final AuthService _authService = Get.find<AuthService>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;

  void togglePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Campos requeridos',
        'Ingresa tu correo y contraseña.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;

      final auth = await _authRepository.login(
        email: email,
        password: password,
      );

      if (auth.token == null || auth.user == null) {
        throw Exception('No se recibió token o usuario desde la API.');
      }

      await _authService.saveSession(token: auth.token!, user: auth.user!);

      Get.snackbar(
        'Bienvenido',
        auth.message,
        snackPosition: SnackPosition.BOTTOM,
      );

      _redirectAfterAuth();
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void goToRegister() {
    Get.toNamed(AppRoutes.register, arguments: Get.arguments);
  }

  void continueAsGuest() {
    _redirectAfterAuth();
  }

  void _redirectAfterAuth() {
    final args = Get.arguments;

    if (args is Map && args['redirect_route'] != null) {
      final redirectRoute = args['redirect_route'].toString();
      final redirectArguments = args['redirect_arguments'];

      Get.offAllNamed(redirectRoute, arguments: redirectArguments);

      return;
    }

    Get.offAllNamed(AppRoutes.home);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
