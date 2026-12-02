import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/cart_item_model.dart';
import '../../../data/models/product_model.dart';
import '../controllers/cart_controller.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: const Text('Mi carrito'),
          actions: [
            IconButton(
              onPressed: controller.loadCart,
              icon: const Icon(Icons.refresh_rounded),
            ),
            if (controller.items.isNotEmpty)
              IconButton(
                onPressed: _confirmClearCart,
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
          ],
        ),
        body: _content(),
        bottomNavigationBar:
            controller.items.isEmpty ? null : _summaryBottomBar(),
      ),
    );
  }

  Widget _content() {
    if (controller.isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (controller.errorMessage.value.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 60,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(
                controller.errorMessage.value,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: controller.loadCart,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.loadCart,
        child: ListView(
          children: const [
            SizedBox(height: 130),
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Tu carrito está vacío.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadCart,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        itemCount: controller.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = controller.items[index];

          return _cartItem(item);
        },
      ),
    );
  }

  Widget _cartItem(CartItemModel item) {
    final product = item.product;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _productImage(product),
          const SizedBox(width: 12),
          Expanded(
            child: _productInfo(item),
          ),
          IconButton(
            onPressed: () => controller.removeItem(item),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _productImage(ProductModel? product) {
    if (product == null || product.image == null || product.image!.isEmpty) {
      return Container(
        width: 85,
        height: 85,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.image_outlined,
          color: Color(0xFF2563EB),
          size: 36,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        product.image!,
        width: 85,
        height: 85,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: 85,
            height: 85,
            color: const Color(0xFFEFF6FF),
            child: const Icon(
              Icons.broken_image_outlined,
              color: Color(0xFF2563EB),
              size: 36,
            ),
          );
        },
      ),
    );
  }

  Widget _productInfo(CartItemModel item) {
    final product = item.product;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product?.name ?? 'Producto',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          product?.brand?.name ?? 'Sin marca',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'S/ ${item.price.toStringAsFixed(2)}',
          style: const TextStyle(
            color: Color(0xFF2563EB),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _quantityButton(
              icon: Icons.remove_rounded,
              onPressed: () => controller.decreaseQuantity(item),
            ),
            Container(
              width: 38,
              alignment: Alignment.center,
              child: Text(
                item.quantity.toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _quantityButton(
              icon: Icons.add_rounded,
              onPressed: () => controller.increaseQuantity(item),
            ),
            const Spacer(),
            Text(
              'S/ ${item.subTotal.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          size: 18,
          color: const Color(0xFF2563EB),
        ),
      ),
    );
  }

  Widget _summaryBottomBar() {
    final summary = controller.summary.value;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.grey.shade200,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _summaryRow(
              'Productos',
              summary.productsCount.toString(),
            ),
            const SizedBox(height: 6),
            _summaryRow(
              'Subtotal',
              'S/ ${summary.subtotal.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 6),
            _summaryRow(
              'Total',
              'S/ ${summary.total.toStringAsFixed(2)}',
              isTotal: true,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: controller.goToCheckout,
                icon: const Icon(Icons.payment_rounded),
                label: const Text('Continuar compra'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.black : Colors.grey,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 17 : 14,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal ? const Color(0xFF2563EB) : Colors.black,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            fontSize: isTotal ? 18 : 14,
          ),
        ),
      ],
    );
  }

  void _confirmClearCart() {
    Get.dialog(
      AlertDialog(
        title: const Text('Vaciar carrito'),
        content: const Text(
          '¿Estás seguro de eliminar todos los productos del carrito?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.clearCart();
            },
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
  }
}