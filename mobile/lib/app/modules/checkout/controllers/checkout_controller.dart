import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter/material.dart';

import '../../../data/models/cart_item_model.dart';
import '../../../data/models/cart_summary_model.dart';
import '../../../data/models/shipping_address_model.dart';
import '../../../data/repositories/checkout_repository.dart';
import '../../../data/repositories/payment_repository.dart';
import '../../../data/repositories/shipping_address_repository.dart';
import '../../../routes/app_routes.dart';

class CheckoutController extends GetxController {
  final CheckoutRepository _checkoutRepository = CheckoutRepository();
  final ShippingAddressRepository _addressRepository =
      ShippingAddressRepository();
  final PaymentRepository _paymentRepository = PaymentRepository();

  final RxBool isLoading = false.obs;
  final RxBool isPlacingOrder = false.obs;
  final RxString errorMessage = ''.obs;

  final RxList<CartItemModel> cartItems = <CartItemModel>[].obs;
  final RxList<ShippingAddressModel> addresses = <ShippingAddressModel>[].obs;

  final Rx<CartSummaryModel> summary = CartSummaryModel.empty().obs;
  final Rxn<ShippingAddressModel> selectedAddress =
      Rxn<ShippingAddressModel>();

  final RxnInt lastOrderId = RxnInt();
  final RxnString lastApprovalUrl = RxnString();

  @override
  void onReady() {
    super.onReady();
    loadCheckoutData();
  }

  Future<void> loadCheckoutData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final addressResult = await _addressRepository.getAddresses();

      addresses.assignAll(addressResult);

      if (selectedAddress.value == null && addresses.isNotEmpty) {
        selectedAddress.value = addresses.first;
      }

      await loadCheckoutSummary();
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCheckoutSummary() async {
    final result = await _checkoutRepository.getCheckout(
      shippingAddressId: selectedAddress.value?.id,
    );

    cartItems.assignAll(result.cartItems);
    summary.value = result.summary;

    if (result.shippingAddress != null) {
      selectedAddress.value = result.shippingAddress;
    }
  }

  Future<void> selectAddress(ShippingAddressModel address) async {
    selectedAddress.value = address;

    try {
      isLoading.value = true;
      await loadCheckoutSummary();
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

  Future<void> createOrderAndPay() async {
    final address = selectedAddress.value;

    if (address == null || address.id == null) {
      Get.snackbar(
        'Dirección requerida',
        'Selecciona una dirección de envío para continuar.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (cartItems.isEmpty) {
      Get.snackbar(
        'Carrito vacío',
        'Agrega productos antes de continuar.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final cartItemIds = cartItems
        .map((item) => item.id)
        .whereType<int>()
        .toList();

    if (cartItemIds.isEmpty) {
      Get.snackbar(
        'Carrito inválido',
        'No se encontraron items válidos para crear la orden.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isPlacingOrder.value = true;

      final orderResult = await _checkoutRepository.placeOrder(
        shippingAddressId: address.id!,
        cartItemIds: cartItemIds,
      );

      final orderId = orderResult.order?.id;

      if (orderId == null) {
        throw Exception('No se recibió el ID de la orden.');
      }

      lastOrderId.value = orderId;

      final paypalResult = await _paymentRepository.createPayPalPayment(
        orderId: orderId,
      );

      if (paypalResult.approvalUrl == null ||
          paypalResult.approvalUrl!.isEmpty) {
        throw Exception('No se recibió la URL de aprobación de PayPal.');
      }

      lastApprovalUrl.value = paypalResult.approvalUrl;

      await openPayPal(paypalResult.approvalUrl!);
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isPlacingOrder.value = false;
    }
  }

  Future<void> openPayPal(String approvalUrl) async {
    final uri = Uri.parse(approvalUrl);

    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!opened) {
      Get.snackbar(
        'PayPal',
        'No se pudo abrir la URL de PayPal.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.dialog(
      AlertDialog(
        title: const Text('Pago iniciado'),
        content: const Text(
          'Se abrió PayPal en el navegador. Después de aprobar o cancelar el pago, vuelve a la app para continuar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void goToAddresses() async {
    await Get.toNamed(AppRoutes.addresses);

    await loadCheckoutData();
  }
}