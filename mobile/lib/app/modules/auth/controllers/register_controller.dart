import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';

class RegisterController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();
  final AuthService _authService = Get.find<AuthService>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmationController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscurePasswordConfirmation = true.obs;

  void togglePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  void togglePasswordConfirmation() {
    obscurePasswordConfirmation.value = !obscurePasswordConfirmation.value;
  }

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();
    final password = passwordController.text.trim();
    final passwordConfirmation = passwordConfirmationController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        passwordConfirmation.isEmpty) {
      Get.snackbar(
        'Campos requeridos',
        'Completa nombre, correo, contraseña y confirmación.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (password != passwordConfirmation) {
      Get.snackbar(
        'Contraseñas no coinciden',
        'La contraseña y su confirmación deben ser iguales.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;

      final auth = await _authRepository.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        phone: phone.isEmpty ? null : phone,
        address: address.isEmpty ? null : address,
      );

      if (auth.token == null || auth.user == null) {
        throw Exception('No se recibió token o usuario desde la API.');
      }

      await _authService.saveSession(token: auth.token!, user: auth.user!);

      Get.snackbar(
        'Cuenta creada',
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

  void goToLogin() {
    Get.offNamed(AppRoutes.login, arguments: Get.arguments);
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
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    passwordController.dispose();
    passwordConfirmationController.dispose();
    super.onClose();
  }
}
