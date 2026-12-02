import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/cart_item_model.dart';
import '../../../data/models/shipping_address_model.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: const Text('Checkout'),
          actions: [
            IconButton(
              onPressed: controller.loadCheckoutData,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: _content(),
        bottomNavigationBar:
            controller.cartItems.isEmpty ? null : _bottomSummary(),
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
                onPressed: controller.loadCheckoutData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.cartItems.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.loadCheckoutData,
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
                'No tienes productos en el checkout.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadCheckoutData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 150),
        children: [
          _sectionTitle('Dirección de envío'),
          const SizedBox(height: 12),
          _addressesSection(),
          const SizedBox(height: 24),
          _sectionTitle('Productos'),
          const SizedBox(height: 12),
          ...controller.cartItems.map(_cartItem),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _addressesSection() {
    if (controller.addresses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFE2E8F0),
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 50,
              color: Colors.grey,
            ),
            const SizedBox(height: 10),
            const Text(
              'No tienes direcciones registradas.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: controller.goToAddresses,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: const Text('Agregar dirección'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        ...controller.addresses.map(_addressCard),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: controller.goToAddresses,
          icon: const Icon(Icons.add_location_alt_outlined),
          label: const Text('Gestionar direcciones'),
        ),
      ],
    );
  }

  Widget _addressCard(ShippingAddressModel address) {
    final isSelected = controller.selectedAddress.value?.id == address.id;

    return InkWell(
      onTap: () => controller.selectAddress(address),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF2563EB)
                : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Radio<int?>(
              value: address.id,
              groupValue: controller.selectedAddress.value?.id,
              onChanged: (_) => controller.selectAddress(address),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.address ?? 'Dirección',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${address.city ?? ''}, ${address.state ?? ''}',
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${address.country ?? ''} - CP: ${address.zipCode ?? '-'}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartItem(CartItemModel item) {
    final product = item.product;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          _productImage(product?.image),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.name ?? 'Producto',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Cantidad: ${item.quantity}',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'S/ ${item.subTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFF2563EB),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _productImage(String? image) {
    if (image == null || image.isEmpty) {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.image_outlined,
          color: Color(0xFF2563EB),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        image,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: 72,
            height: 72,
            color: const Color(0xFFEFF6FF),
            child: const Icon(
              Icons.broken_image_outlined,
              color: Color(0xFF2563EB),
            ),
          );
        },
      ),
    );
  }

  Widget _bottomSummary() {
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
                onPressed: controller.isPlacingOrder.value
                    ? null
                    : controller.createOrderAndPay,
                icon: const Icon(Icons.paypal_outlined),
                label: Text(
                  controller.isPlacingOrder.value
                      ? 'Procesando...'
                      : 'Crear orden y pagar con PayPal',
                ),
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
}