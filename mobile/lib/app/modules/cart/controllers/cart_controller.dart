import 'package:get/get.dart';

import '../../../routes/app_routes.dart';

import '../../../data/models/cart_item_model.dart';
import '../../../data/models/cart_summary_model.dart';
import '../../../data/repositories/cart_repository.dart';

class CartController extends GetxController {
  final CartRepository _cartRepository = CartRepository();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxList<CartItemModel> items = <CartItemModel>[].obs;
  final Rx<CartSummaryModel> summary = CartSummaryModel.empty().obs;

  @override
  void onReady() {
    super.onReady();
    loadCart();
  }

  Future<void> loadCart() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _cartRepository.getCart();

      items.assignAll(result.items);
      summary.value = result.summary;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> increaseQuantity(CartItemModel item) async {
    if (item.id == null) return;

    final newQuantity = item.quantity + 1;

    await updateQuantity(
      cartItemId: item.id!,
      quantity: newQuantity,
    );
  }

  Future<void> decreaseQuantity(CartItemModel item) async {
    if (item.id == null) return;

    final newQuantity = item.quantity - 1;

    if (newQuantity <= 0) {
      await removeItem(item);
      return;
    }

    await updateQuantity(
      cartItemId: item.id!,
      quantity: newQuantity,
    );
  }

  Future<void> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    try {
      final updatedItem = await _cartRepository.updateCartItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );

      final index = items.indexWhere((item) => item.id == cartItemId);

      if (index != -1) {
        items[index] = updatedItem;
      }

      summary.value = await _cartRepository.getSummary();
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> removeItem(CartItemModel item) async {
    if (item.id == null) return;

    try {
      await _cartRepository.removeCartItem(
        cartItemId: item.id!,
      );

      items.removeWhere((cartItem) => cartItem.id == item.id);
      summary.value = await _cartRepository.getSummary();

      Get.snackbar(
        'Carrito',
        'Producto eliminado del carrito.',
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

  Future<void> clearCart() async {
    if (items.isEmpty) return;

    try {
      await _cartRepository.clearCart();

      items.clear();
      summary.value = CartSummaryModel.empty();

      Get.snackbar(
        'Carrito',
        'Carrito vaciado correctamente.',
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

  void goToCheckout() {
    if (items.isEmpty) {
      Get.snackbar(
        'Carrito vacío',
        'Agrega productos antes de continuar.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.toNamed(AppRoutes.checkout, preventDuplicates: false);
  }


}