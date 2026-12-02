import 'package:get/get.dart';

import '../controllers/orders_controller.dart';

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<OrdersController>()) {
      Get.delete<OrdersController>(force: true);
    }

    Get.put<OrdersController>(OrdersController());
  }
}
