import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/order_item_model.dart';
import '../../../data/models/order_model.dart';
import '../controllers/order_detail_controller.dart';

class OrderDetailView extends GetView<OrderDetailController> {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: Text('Orden #${controller.order.value?.id ?? ''}'),
          actions: [
            IconButton(
              onPressed: controller.loadOrderDetail,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: _content(),
        bottomNavigationBar: _bottomActions(),
      ),
    );
  }

  Widget _content() {
    if (controller.isLoading.value && controller.order.value == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.order.value == null) {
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
                onPressed: controller.loadOrderDetail,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final order = controller.order.value;

    if (order == null) {
      return const Center(
        child: Text('Orden no encontrada.'),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadOrderDetail,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          _summary(order),
          const SizedBox(height: 20),
          _address(order),
          const SizedBox(height: 20),
          const Text(
            'Productos',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (order.items.isEmpty)
            const Text('No hay productos asociados a esta orden.'),
          ...order.items.map(_itemCard),
        ],
      ),
    );
  }

  Widget _summary(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _row('Orden', '#${order.id ?? '-'}'),
          const SizedBox(height: 8),
          _row('Estado', _statusLabel(order.status)),
          const SizedBox(height: 8),
          _row(
            'Total',
            'S/ ${order.totalPrice.toStringAsFixed(2)}',
            isTotal: true,
          ),
          const SizedBox(height: 8),
          _row(
            'Pago',
            order.latestPayment?.status ??
                order.payment?.status ??
                'Sin información',
          ),
        ],
      ),
    );
  }

  Widget _address(OrderModel order) {
    final address = order.shippingAddress;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: Color(0xFF2563EB),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: address == null
                ? const Text('No hay dirección asociada.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        address.address ?? '',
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
    );
  }

  Widget _itemCard(OrderItemModel item) {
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
          _image(product?.image),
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
                  'Subtotal: S/ ${item.subtotal.toStringAsFixed(2)}',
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

  Widget _image(String? image) {
    if (image == null || image.isEmpty) {
      return Container(
        width: 74,
        height: 74,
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
        width: 74,
        height: 74,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: 74,
            height: 74,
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

  Widget? _bottomActions() {
    final order = controller.order.value;

    if (order == null || order.status != 'pending') {
      return null;
    }

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: ElevatedButton.icon(
          onPressed: controller.isCancelling.value
              ? null
              : _confirmCancelOrder,
          icon: const Icon(Icons.cancel_outlined),
          label: Text(
            controller.isCancelling.value
                ? 'Cancelando...'
                : 'Cancelar orden',
          ),
        ),
      ),
    );
  }

  void _confirmCancelOrder() {
    Get.dialog(
      AlertDialog(
        title: const Text('Cancelar orden'),
        content: const Text(
          '¿Estás seguro de cancelar esta orden?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.cancelOrder();
            },
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _row(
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

  String _statusLabel(String? status) {
    if (status == 'paid') return 'Pagada';
    if (status == 'shipped') return 'Enviada';
    if (status == 'cancelled') return 'Cancelada';
    return 'Pendiente';
  }
}