import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/user_model.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';

class ProfileController extends GetxController {
  final ProfileRepository _profileRepository = ProfileRepository();
  final AuthService _authService = Get.find<AuthService>();

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isPasswordSaving = false.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<UserModel> user = Rxn<UserModel>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  final currentPasswordController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmationController = TextEditingController();

  final RxBool obscureCurrentPassword = true.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscurePasswordConfirmation = true.obs;

  @override
  void onReady() {
    super.onReady();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _profileRepository.getProfile();

      user.value = result;
      await _authService.updateCurrentUser(result);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void prepareProfileForm() {
    final currentUser = user.value;

    nameController.text = currentUser?.name ?? '';
    phoneController.text = currentUser?.phone ?? '';
    addressController.text = currentUser?.address ?? '';
  }

  Future<void> updateProfile() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();

    if (name.isEmpty) {
      Get.snackbar(
        'Campo requerido',
        'El nombre es obligatorio.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSaving.value = true;

      final result = await _profileRepository.updateProfile(
        name: name,
        phone: phone.isEmpty ? null : phone,
        address: address.isEmpty ? null : address,
      );

      user.value = result;
      await _authService.updateCurrentUser(result);

      Get.back();

      Get.snackbar(
        'Perfil',
        'Perfil actualizado correctamente.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> changePassword() async {
    final currentPassword = currentPasswordController.text.trim();
    final password = passwordController.text.trim();
    final passwordConfirmation = passwordConfirmationController.text.trim();

    if (currentPassword.isEmpty ||
        password.isEmpty ||
        passwordConfirmation.isEmpty) {
      Get.snackbar(
        'Campos requeridos',
        'Completa todos los campos.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (password != passwordConfirmation) {
      Get.snackbar(
        'Contraseñas no coinciden',
        'La nueva contraseña y su confirmación deben ser iguales.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isPasswordSaving.value = true;

      await _profileRepository.changePassword(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      currentPasswordController.clear();
      passwordController.clear();
      passwordConfirmationController.clear();

      Get.back();

      Get.snackbar(
        'Contraseña',
        'Contraseña actualizada correctamente.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isPasswordSaving.value = false;
    }
  }

  void goToAddresses() {
    Get.toNamed(AppRoutes.addresses);
  }

  void toggleCurrentPassword() {
    obscureCurrentPassword.value = !obscureCurrentPassword.value;
  }

  void togglePassword() {
    obscurePassword.value = !obscurePassword.value;
  }

  void togglePasswordConfirmation() {
    obscurePasswordConfirmation.value = !obscurePasswordConfirmation.value;
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();

    currentPasswordController.dispose();
    passwordController.dispose();
    passwordConfirmationController.dispose();

    super.onClose();
  }
}
