import 'package:get/get.dart';

import '../controllers/shipping_addresses_controller.dart';

class ShippingAddressesBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<ShippingAddressesController>()) {
      Get.delete<ShippingAddressesController>(force: true);
    }

    Get.put<ShippingAddressesController>(ShippingAddressesController());
  }
}
