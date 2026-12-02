import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/shipping_address_model.dart';
import '../../../data/repositories/shipping_address_repository.dart';

class ShippingAddressesController extends GetxController {
  final ShippingAddressRepository _repository = ShippingAddressRepository();

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;

  final RxList<ShippingAddressModel> addresses = <ShippingAddressModel>[].obs;
  final Rxn<ShippingAddressModel> selectedAddress = Rxn<ShippingAddressModel>();

  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final countryController = TextEditingController(text: 'Perú');

  bool get isEditing => selectedAddress.value != null;

  @override
  void onReady() {
    super.onReady();
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _repository.getAddresses();

      addresses.assignAll(result);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void prepareCreateForm() {
    selectedAddress.value = null;

    addressController.clear();
    cityController.clear();
    stateController.clear();
    zipCodeController.clear();
    countryController.text = 'Perú';
  }

  void prepareEditForm(ShippingAddressModel address) {
    selectedAddress.value = address;

    addressController.text = address.address ?? '';
    cityController.text = address.city ?? '';
    stateController.text = address.state ?? '';
    zipCodeController.text = address.zipCode ?? '';
    countryController.text = address.country ?? 'Perú';
  }

  Future<void> saveAddress() async {
    final address = addressController.text.trim();
    final city = cityController.text.trim();
    final state = stateController.text.trim();
    final zipCode = zipCodeController.text.trim();
    final country = countryController.text.trim();

    if (address.isEmpty ||
        city.isEmpty ||
        state.isEmpty ||
        zipCode.isEmpty ||
        country.isEmpty) {
      Get.snackbar(
        'Campos requeridos',
        'Completa todos los campos de la dirección.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSaving.value = true;

      if (isEditing) {
        final id = selectedAddress.value!.id;

        if (id == null) {
          Get.snackbar(
            'Error',
            'No se encontró el ID de la dirección.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }

        final updated = await _repository.updateAddress(
          id: id,
          address: address,
          city: city,
          state: state,
          zipCode: zipCode,
          country: country,
        );

        final index = addresses.indexWhere((item) => item.id == id);

        if (index != -1) {
          addresses[index] = updated;
        }

        closeAddressForm();

        Get.snackbar(
          'Dirección',
          'Dirección actualizada correctamente.',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        final created = await _repository.createAddress(
          address: address,
          city: city,
          state: state,
          zipCode: zipCode,
          country: country,
        );

        addresses.insert(0, created);

        closeAddressForm();

        Get.snackbar(
          'Dirección',
          'Dirección creada correctamente.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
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

  Future<void> deleteAddress(ShippingAddressModel address) async {
    if (address.id == null) return;

    try {
      await _repository.deleteAddress(address.id!);

      addresses.removeWhere((item) => item.id == address.id);

      Get.snackbar(
        'Dirección',
        'Dirección eliminada correctamente.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void closeAddressForm() {
    FocusManager.instance.primaryFocus?.unfocus();

    if (Get.isBottomSheetOpen == true) {
      Get.back();
    }
  }

  @override
  void onClose() {
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    zipCodeController.dispose();
    countryController.dispose();

    super.onClose();
  }
}
