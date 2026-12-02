import 'package:get/get.dart';

import '../controllers/checkout_controller.dart';

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<CheckoutController>()) {
      Get.delete<CheckoutController>(force: true);
    }

    Get.put<CheckoutController>(
      CheckoutController(),
    );
  }
}