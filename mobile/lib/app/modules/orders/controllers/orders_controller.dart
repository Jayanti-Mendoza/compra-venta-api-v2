import 'package:get/get.dart';

import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../routes/app_routes.dart';

class OrdersController extends GetxController {
  final OrderRepository _orderRepository = OrderRepository();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString selectedStatus = ''.obs;

  final RxList<OrderModel> orders = <OrderModel>[].obs;

  @override
  void onReady() {
    super.onReady();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _orderRepository.getOrders(
        status: selectedStatus.value.isEmpty ? null : selectedStatus.value,
      );

      orders.assignAll(result);
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void changeStatus(String status) {
    selectedStatus.value = status;
    loadOrders();
  }

  void clearFilter() {
    selectedStatus.value = '';
    loadOrders();
  }

  Future<void> goToDetail(OrderModel order) async {
    if (order.id == null) return;

    final result = await Get.toNamed(
      AppRoutes.orderDetail,
      arguments: {'order_id': order.id, 'order': order},
    );

    if (result is Map && result['refresh'] == true) {
      final updatedOrder = result['order'];

      if (updatedOrder is OrderModel) {
        final index = orders.indexWhere((item) => item.id == updatedOrder.id);

        if (index != -1) {
          orders[index] = updatedOrder;
        }
      }

      await loadOrders();
    }
  }
}
