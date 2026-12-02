import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';

class OrderDetailController extends GetxController {
  final OrderRepository _orderRepository = OrderRepository();

  final RxBool isLoading = false.obs;
  final RxBool isCancelling = false.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<OrderModel> order = Rxn<OrderModel>();

  int? orderId;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    if (args is Map) {
      orderId = int.tryParse(args['order_id']?.toString() ?? '');

      if (args['order'] is OrderModel) {
        order.value = args['order'] as OrderModel;
      }
    }
  }

  @override
  void onReady() {
    super.onReady();
    loadOrderDetail();
  }

  Future<void> loadOrderDetail() async {
    if (orderId == null) {
      errorMessage.value = 'No se recibió el ID de la orden.';
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _orderRepository.getOrderDetail(orderId!);

      order.value = result;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> cancelOrder() async {
    final currentOrder = order.value;

    if (currentOrder == null || currentOrder.id == null) return;

    if (currentOrder.status != 'pending') {
      Get.snackbar(
        'Orden',
        'Solo puedes cancelar órdenes pendientes.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isCancelling.value = true;

      await _orderRepository.cancelOrder(currentOrder.id!);

      Get.snackbar(
        'Orden',
        'Orden cancelada correctamente.',
        snackPosition: SnackPosition.BOTTOM,
      );

      await Future.delayed(const Duration(milliseconds: 600));

      Get.offNamed(
        AppRoutes.orders,
        arguments: {'refresh': true},
        preventDuplicates: false,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCancelling.value = false;
    }
  }

}
