import 'package:get/get.dart';

import '../controllers/order_detail_controller.dart';

class OrderDetailBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<OrderDetailController>()) {
      Get.delete<OrderDetailController>(force: true);
    }

    Get.put<OrderDetailController>(OrderDetailController());
  }
}
